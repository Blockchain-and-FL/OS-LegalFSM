// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA = Party("Bioeq IP AG", 0x123... /* replace with actual address */, false);
    Party public partyB = Party("Coherus BioSciences, Inc.", 0x456... /* replace with actual address */, false);

    uint256 public executionDate = 1572652800; // 2019-11-02
    uint256 public signDate;
    uint256 public effectivePeriod = 5 * 365 days;
    bool public isTerminated = false;
    uint256 public terminationNoticePeriod = 18 * 30 days; // 18 months
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public marketShareRequirement = 20;
    bool public marketShareAchieved = false;
    bool public competitiveProductSold = false;
    bool public controlChange = false;
    bool public isCompetitor = false;
    bool public transferStatus = false;
    bool public auditStatus = false;
    uint256 public royaltyRatePreSale = 10;
    uint256 public royaltyRatePostSale = 15;
    uint256 public firstSaleDate;
    bool public minimumResourceCommitment = true;
    bool public jointInventions = false;
    bool public trademarkLicenseGranted = false;
    address public biologicsLicense = partyB.wallet;
    uint256 public costPrice = 500;
    uint256 public remedyDate;
    uint256 public endDate;
    uint256 public violationDate;
    string public violationDetails;

    event StateTransition(State from, State to);
    event SignAgreement();
    event RecordFirstSale();
    event CheckMarketShare();
    event CheckRemedyPeriod();
    event SellCompetitiveProduct();
    event ChangeControl();
    event PayRoyalty();
    event ConductAudit();
    event CreateJointInvention();
    event GrantTrademarkLicense();
    event NotifyTermination();
    event TerminateAgreement();
    event TransferBiologicsLicense();
    event HandleInventory();
    event PoachEmployee();

    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Unauthorized: Not party A");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized: Not party B");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized: Not a valid party");
        _;
    }

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public onlyEitherParty {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            signDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit SignAgreement();
    }

    function recordFirstSale() public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= executionDate + effectivePeriod, "Outside effective period.");
        require(firstSaleDate == 0, "First sale already recorded.");

        firstSaleDate = block.timestamp;
        emit RecordFirstSale();
    }

    function checkMarketShare(uint256 marketShare) public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > firstSaleDate, "First sale not recorded.");

        if (marketShare < marketShareRequirement && remedyDate != 0) {
            remedyDate = block.timestamp;
        } else {
            marketShareAchieved = true;
        }
        emit CheckMarketShare();
    }

    function checkRemedyPeriod(uint256 marketShare) public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > remedyDate + 3 * 30 days, "Remedy period not passed.");
        require(marketShare < marketShareRequirement, "Market share requirement met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
        emit CheckRemedyPeriod();
    }

    function sellCompetitiveProduct(bool competitiveProductSoldInput) public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(competitiveProductSoldInput, "Competitive product not sold.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
        emit SellCompetitiveProduct();
    }

    function changeControl(bool controlChanged, bool isCompetitorInput) public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(controlChanged && isCompetitorInput, "Control change conditions not met.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
        emit ChangeControl();
    }

    function payRoyalty(uint256 saleAmount) public payable onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > executionDate, "Execution date not reached.");

        uint256 royalty;
        if (firstSaleDate == 0) {
            firstSaleDate = block.timestamp;
            royalty = (saleAmount * royaltyRatePreSale) / 100;
        } else {
            royalty = (saleAmount * royaltyRatePostSale) / 100;
        }

        require(msg.value >= royalty, "Insufficient royalty payment.");
        payable(partyA.wallet).transfer(royalty);
        emit PayRoyalty();
    }

    function conductAudit() public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > executionDate, "Execution date not reached.");
        require(block.timestamp <= executionDate + effectivePeriod, "Outside effective period.");

        auditStatus = true;
        emit ConductAudit();
    }

    function createJointInvention() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > executionDate, "Execution date not reached.");
        require(block.timestamp <= executionDate + effectivePeriod, "Outside effective period.");

        jointInventions = true;
        // Grant non-exclusive, royalty-free, global license to both parties
        emit CreateJointInvention();
    }

    function grantTrademarkLicense() public onlyPartyB {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(isTerminated && !trademarkLicenseGranted, "Trademark license conditions not met.");

        trademarkLicenseGranted = true;
        // Grant trademark license to partyA
        emit GrantTrademarkLicense();
    }

    function notifyTermination() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice period passed.");
        require(block.timestamp > firstSaleDate + 12 * 30 days, "First sale conditions not met.");

        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate, "End date passed.");
        require(terminationNoticeDate != 0, "Termination notice not given.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
        emit TerminateAgreement();
    }

    function transferBiologicsLicense() public onlyPartyB {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(block.timestamp <= terminationDate + 30 days, "Transfer period expired.");

        biologicsLicense = partyA.wallet;
        emit TransferBiologicsLicense();
    }

    function handleInventory(string memory inventoryDecision, uint256 inventoryQuantity) public onlyPartyB {
        require(currentState == State.Terminated, "Invalid state transition.");

        if (block.timestamp <= terminationDate + 45 days) {
            if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256(abi.encodePacked("sell"))) {
                // Allow partyB to continue sales for 45 days
                // After 45 days, update inventoryStatus to "expired"
            } else if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256(abi.encodePacked("transfer"))) {
                uint256 transferAmount = inventoryQuantity * costPrice;
                require(msg.value >= transferAmount, "Insufficient transfer amount.");
                payable(partyA.wallet).transfer(transferAmount);
                // Update inventoryStatus to "transferred"
            }
        }
        emit HandleInventory();
    }

    function poachEmployee(bool isHiredEmployee) public onlyEitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= executionDate + 8 * 365 days, "No-poach clause period expired.");
        require(isHiredEmployee, "Hired employee condition not met.");

        violationDate = block.timestamp;
        violationDetails = "Violation of no-poach clause";
        currentState = State.Violated;
        emit StateTransition(State.Active, State.Violated);
        emit PoachEmployee();
    }
}
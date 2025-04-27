pragma solidity ^0.8.0;

contract MultiPartyAgreementFSM {

    // Define actor structures
    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    // Define roles
    Party public partyA;
    Party public partyB;

    // Contract states
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    // Timestamps and durations
    uint public executionDate;
    uint public signDate;
    uint public effectivePeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public firstSaleDate;
    uint public remedyDate;

    // Contract specific variables
    uint public marketShareRequirement;
    bool public marketShareAchieved;
    bool public competitiveProductSold;
    bool public controlChange;
    bool public isCompetitor;
    bool public isTerminated;
    string public IPRightsOwner;
    bool public transferStatus;
    bool public auditStatus;
    uint public royaltyRatePreSale;
    uint public royaltyRatePostSale;
    bool public minimumResourceCommitment;
    bool public jointInventions;
    bool public trademarkLicenseGranted;
    address public biologicsLicense;
    uint public costPrice;

    // Violation details
    string public violationDetails;
    uint public violationDate;

    event StateTransition(State from, State to);
    event SignAgreement(address actor);
    event RecordFirstSale();
    event CheckMarketShare();
    event CheckRemedyPeriod();
    event SellCompetitiveProduct();
    event ControlChange();
    event PayRoyalty();
    event ConductAudit();
    event CreateJointInvention();
    event GrantTrademarkLicense();
    event NotifyTermination();
    event TerminateAgreement();
    event TransferBiologicsLicense();
    event HandleInventory();
    event PoachEmployee();

    constructor(address _partyA, string memory _nameA, address _partyB, string memory _nameB) {
        partyA = Party(_nameA, _partyA, false);
        partyB = Party(_nameB, _partyB, false);
        currentState = State.Draft;
        executionDate = 1572652800; // 2019-11-02
        effectivePeriod = 5 * 365 days;
        terminationNoticePeriod = 18 * 30 days;
        marketShareRequirement = 20;
        royaltyRatePreSale = 10;
        royaltyRatePostSale = 15;
        biologicsLicense = _partyB;
        costPrice = 500;
    }

    modifier onlyInState(State _state) {
        require(currentState == _state, "Invalid state transition.");
        _;
    }

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized actor.");
        _;
    }

    function signAgreement() external onlyInState(State.Draft) onlyParty {
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        emit SignAgreement(msg.sender);

        if (partyA.signed && partyB.signed) {
            signDate = block.timestamp;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function recordFirstSale() external onlyInState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized actor.");
        require(block.timestamp <= (executionDate + effectivePeriod), "Outside effective period.");
        require(firstSaleDate == 0, "First sale already recorded.");

        firstSaleDate = block.timestamp;
        emit RecordFirstSale();
    }

    function checkMarketShare(uint marketShare) external onlyInState(State.Active) {
        require(msg.sender == partyA.wallet, "Unauthorized actor.");
        require(block.timestamp > firstSaleDate, "First sale not yet conducted.");

        if (marketShare < marketShareRequirement && remedyDate != 0) {
            remedyDate = block.timestamp;
        } else {
            marketShareAchieved = true;
        }

        emit CheckMarketShare();
    }

    function checkRemedyPeriod(uint marketShare) external onlyInState(State.Active) {
        require(msg.sender == partyA.wallet, "Unauthorized actor.");
        require(block.timestamp > remedyDate + 3 *30 days, "Remedy period not completed.");
        require(marketShare < marketShareRequirement, "Market share requirement met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;

        emit CheckRemedyPeriod();
        emit StateTransition(State.Active, State.Terminated);
    }

    function sellCompetitiveProduct(bool competitiveProductSold) external onlyInState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized actor.");
        require(competitiveProductSold, "Competitive product not sold.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;

        emit SellCompetitiveProduct();
        emit StateTransition(State.Active, State.Terminated);
    }

    function handleControlChange(bool controlChanged, bool newIsCompetitor) external onlyInState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized actor.");
        require(controlChanged && newIsCompetitor, "Control change or competitor status unmet.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;

        emit ControlChange();
        emit StateTransition(State.Active, State.Terminated);
    }

    function payRoyalty(uint saleAmount) external onlyInState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized actor.");
        require(block.timestamp > executionDate, "Cannot pay royalty yet.");

        uint royalty;

        if (firstSaleDate == 0) {
            firstSaleDate = block.timestamp;
            royalty = (saleAmount * royaltyRatePreSale) / 100;
        } else {
            royalty = (saleAmount * royaltyRatePostSale) / 100;
        }

        payable(partyA.wallet).transfer(royalty);

        emit PayRoyalty();
    }

    function conductAudit() external onlyInState(State.Active) {
        require(msg.sender == partyA.wallet, "Unauthorized actor.");
        require(block.timestamp > executionDate, "Audit not permissible.");
        require(block.timestamp <= (executionDate + effectivePeriod), "Audit outside effective period.");

        auditStatus = true;

        emit ConductAudit();
    }

    function createJointInvention() external onlyInState(State.Active) onlyParty {
        require(block.timestamp > executionDate, "Joint invention not permissible.");
        require(block.timestamp <= (executionDate + effectivePeriod), "Outside effective period.");

        jointInventions = true;
        // Grant non-exclusive, royalty-free, global license to both parties
        // [Implement logic for license grant as per requirements]

        emit CreateJointInvention();
    }

    function grantTrademarkLicense() external onlyInState(State.Terminated) {
        require(msg.sender == partyB.wallet, "Unauthorized actor.");
        require(isTerminated, "Agreement not terminated.");
        require(!trademarkLicenseGranted, "Trademark license already granted.");

        trademarkLicenseGranted = true;
        // Grant trademark license to partyA
        // [Implement logic for trademark license grant]

        emit GrantTrademarkLicense();
    }

    function notifyTermination() external onlyInState(State.Active) onlyParty {
        require(block.timestamp < (terminationNoticePeriod + terminationDate), "Outside termination notice period.");
        require(block.timestamp > firstSaleDate + 12 * 30 days, "12-month requirement unmet.");

        terminationNoticeDate = block.timestamp;

        emit NotifyTermination();
    }

    function terminateAgreement() external onlyInState(State.Active) {
        require(block.timestamp < (executionDate + effectivePeriod), "Past agreement period.");
        require(terminationNoticeDate != 0, "Termination notice not yet recorded.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;

        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function transferBiologicsLicense() external onlyInState(State.Terminated) {
        require(msg.sender == partyB.wallet, "Unauthorized actor.");
        require(block.timestamp <= terminationDate + 30 days, "Past biologics license transfer period.");

        biologicsLicense = partyA.wallet;

        emit TransferBiologicsLicense();
    }

    function handleInventory(string memory inventoryDecision, uint inventoryQuantity) external onlyInState(State.Terminated) {
        require(msg.sender == partyB.wallet, "Unauthorized actor.");

        if (block.timestamp <= terminationDate + 45 days) {
            if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256("sell")) {
                // Allow sales for 45 days
                // Implement sales logic here
            } else if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256("transfer")) {
                uint transferAmount = inventoryQuantity * costPrice;
                payable(partyA.wallet).transfer(transferAmount);
                // Implement transfer logic here
            }
        }

        emit HandleInventory();
    }

    function poachEmployee(bool isHiredEmployee) external onlyParty {
        require(currentState == State.Active || currentState == State.Violated, "Invalid state for poaching.");
        require(block.timestamp <= executionDate + 8 * 365 days, "No-poach clause period expired.");
        require(isHiredEmployee, "No employee poached.");

        violationDate = block.timestamp;
        violationDetails = "Violation of no-poach clause";
        currentState = State.Violated;

        emit PoachEmployee();
        emit StateTransition(State.Active, State.Violated);
    }

    receive() external payable {}
    fallback() external payable {}
}
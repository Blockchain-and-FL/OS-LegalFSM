// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;
    
    address public partyA;
    address public partyB;

    bool public partyASigned = false;
    bool public partyBSigned = false;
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
    string public IPRights;
    bool public transferStatus = false;
    bool public auditStatus = false;
    uint256 public royaltyRatePreSale = 10;
    uint256 public royaltyRatePostSale = 15;
    uint256 public firstSaleDate;
    bool public minimumResourceCommitment = true;
    bool public jointInventions = false;
    bool public trademarkLicenseGranted = false;
    address public biologicsLicense;
    uint256 public costPrice = 500;
    uint256 public remedyDate;
    uint256 public endDate;
    uint256 public violationDate;
    string public violationDetails;

    event StateTransition(State previousState, State newState);
    event SignAgreement(address actor);
    event RecordFirstSale();
    event CheckMarketShare(uint256 marketShare);
    event CheckRemedyPeriod(uint256 marketShare);
    event SellCompetitiveProduct();
    event ChangeControl(bool controlChanged, bool isCompetitor);
    event PayRoyalty(uint256 saleAmount, uint256 royalty);
    event ConductAudit();
    event CreateJointInvention();
    event GrantTrademarkLicense();
    event NotifyTermination();
    event TerminateAgreement();
    event TransferBiologicsLicense();
    event HandleInventory(string inventoryDecision, uint256 inventoryQuantity);
    event PoachEmployee(bool isHiredEmployee);

    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        IPRights = "Bioeq IP AG";
        currentState = State.Draft;
    }

    modifier onlyParty(address actor) {
        require(actor == partyA || actor == partyB, "Unauthorized party.");
        _;
    }

    function signAgreement() public onlyParty(msg.sender) {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            signDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit SignAgreement(msg.sender);
    }

    function recordFirstSale() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= executionDate + effectivePeriod, "Effective period expired.");
        require(firstSaleDate == 0, "First sale date already recorded.");
        firstSaleDate = block.timestamp;
        emit RecordFirstSale();
    }

    function checkMarketShare(uint256 marketShare) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(firstSaleDate != 0, "First sale not recorded yet.");
        if (marketShare < marketShareRequirement && remedyDate != 0) {
            remedyDate = block.timestamp;
        } else {
            marketShareAchieved = true;
        }
        emit CheckMarketShare(marketShare);
    }

    function checkRemedyPeriod(uint256 marketShare) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp >= remedyDate + 3 * 30 days, "Remedy period not yet over.");
        require(marketShare < marketShareRequirement, "Market share requirement met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit CheckRemedyPeriod(marketShare);
        emit StateTransition(State.Active, State.Terminated);
    }

    function sellCompetitiveProduct(bool sold) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(sold, "Competitive product not sold.");
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit SellCompetitiveProduct();
        emit StateTransition(State.Active, State.Terminated);
    }

    function changeControl(bool controlChanged, bool isCompetitor) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(controlChanged && isCompetitor, "Control change conditions not met.");
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit ChangeControl(controlChanged, isCompetitor);
        emit StateTransition(State.Active, State.Terminated);
    }

    function payRoyalty(uint256 saleAmount) public payable {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > executionDate, "Execution date not reached.");
        uint256 royalty;
        if (firstSaleDate == 0) {
            firstSaleDate = block.timestamp;
            royalty = (saleAmount * royaltyRatePreSale) / 100;
        } else {
            royalty = (saleAmount * royaltyRatePostSale) / 100;
        }
        require(msg.value == royalty, "Incorrect royalty amount.");
        payable(partyA).transfer(royalty);
        emit PayRoyalty(saleAmount, royalty);
    }

    function conductAudit() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > executionDate && block.timestamp <= executionDate + effectivePeriod, "Outside audit period.");
        auditStatus = true;
        emit ConductAudit();
    }

    function createJointInvention() public onlyParty(msg.sender) {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > executionDate && block.timestamp <= executionDate + effectivePeriod, "Outside invention period.");
        jointInventions = true;
        // Additional logic for granting license can be implemented here
        emit CreateJointInvention();
    }

    function grantTrademarkLicense() public {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(isTerminated, "Agreement not terminated.");
        require(!trademarkLicenseGranted, "Trademark license already granted.");
        trademarkLicenseGranted = true;
        // Additional logic for granting trademark can be implemented here
        emit GrantTrademarkLicense();
    }

    function notifyTermination() public onlyParty(msg.sender) {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice period passed.");
        require(block.timestamp >= firstSaleDate + 12 * 30 days, "12 months after first sale required.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < endDate, "End date passed.");
        require(terminationNoticeDate != 0, "Termination notice not provided.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function transferBiologicsLicense() public {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= terminationDate + 30 days, "Biologics license transfer period expired.");
        biologicsLicense = partyA;
        emit TransferBiologicsLicense();
    }

    function handleInventory(string memory inventoryDecision, uint256 inventoryQuantity) public {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= terminationDate + 45 days, "Inventory handling period expired.");
        if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256(abi.encodePacked("sell"))) {
            // Logic for selling inventory can be implemented here, e.g. allow sales for 45 days
        } else if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256(abi.encodePacked("transfer"))) {
            uint256 transferAmount = inventoryQuantity * costPrice;
            payable(partyA).transfer(transferAmount);
            // Logic for updating inventory status can be implemented here
        }
        emit HandleInventory(inventoryDecision, inventoryQuantity);
    }

    function poachEmployee(bool isHiredEmployee) public onlyParty(msg.sender) {
        require(currentState == State.Active, "Invalid state transition.");
        require(isHiredEmployee, "No poaching violation.");
        require(block.timestamp <= executionDate + 8 * 365 days, "No poach period expired.");
        violationDate = block.timestamp;
        violationDetails = "Violation of no-poach clause";
        currentState = State.Violated;
        emit PoachEmployee(isHiredEmployee);
        emit StateTransition(State.Active, State.Violated);
    }
}
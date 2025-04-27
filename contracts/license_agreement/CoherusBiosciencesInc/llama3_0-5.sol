pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated }

    address public partyA;
    address public partyB;
    bool public partyASigned;
    bool public partyBSigned;
    uint public executionDate;
    uint public signDate;
    uint public effectivePeriod;
    bool public isTerminated;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public marketShareRequirement;
    bool public marketShareAchieved;
    bool public competitiveProductSold;
    bool public controlChange;
    bool public isCompetitor;
    string public IPRights;
    bool public transferStatus;
    bool public auditStatus;
    uint public royaltyRatePreSale;
    uint public royaltyRatePostSale;
    uint public firstSaleDate;
    bool public minimumResourceCommitment;
    bool public jointInventions;
    bool public trademarkLicenseGranted;
    address public biologicsLicense;
    uint public costPrice;
    uint public remedyDate;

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

    constructor() {
        partyA = payable(address(uint160(uint256(keccak256(abi.encodePacked("Bioeq IP AG"))))));
        partyB = payable(address(uint160(uint256(keccak256(abi.encodePacked("Coherus BioSciences, Inc."))))));
        executionDate = 1572619200; // 2019-11-02
        effectivePeriod = 5 * 365 days;
        terminationNoticePeriod = 18 months;
        marketShareRequirement = 20;
        royaltyRatePreSale = 10;
        royaltyRatePostSale = 15;
        costPrice = 500;
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            signDate = block.timestamp;
            uint endDate = executionDate + effectivePeriod;
        }
        currentState = State.active;
        emit SignAgreement();
        emit StateTransition(State.draft, State.active);
    }

    function recordFirstSale() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= executionDate + effectivePeriod, "Effective period ended.");
        require(firstSaleDate == 0, "First sale date already recorded.");
        firstSaleDate = block.timestamp;
        emit RecordFirstSale();
    }

    function checkMarketShare(uint marketShare) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > firstSaleDate, "First sale date not recorded.");
        if (marketShare < marketShareRequirement && remedyDate != 0) {
            remedyDate = block.timestamp;
        } else {
            marketShareAchieved = true;
        }
        emit CheckMarketShare();
    }

    function checkRemedyPeriod(uint marketShare) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > remedyDate + 3 months, "Remedy period not ended.");
        require(marketShare < marketShareRequirement, "Market share requirement met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit CheckRemedyPeriod();
        emit StateTransition(State.active, State.terminated);
    }

    function sellCompetitiveProduct(bool competitiveProductSold_) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(competitiveProductSold_, "Competitive product not sold.");
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit SellCompetitiveProduct();
        emit StateTransition(State.active, State.terminated);
    }

    function changeControl(bool controlChanged_, bool isCompetitor_) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(controlChanged_ && isCompetitor_, "Control change or competitor status not met.");
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit ChangeControl();
        emit StateTransition(State.active, State.terminated);
    }

    function payRoyalty(uint saleAmount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > executionDate, "Execution date not reached.");
        if (firstSaleDate == 0) {
            firstSaleDate = block.timestamp;
            uint royalty = saleAmount * royaltyRatePreSale / 100;
            safeTransfer(payable(partyA), royalty);
        } else {
            uint royalty = saleAmount * royaltyRatePostSale / 100;
            safeTransfer(payable(partyA), royalty);
        }
        emit PayRoyalty();
    }

    function conductAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > executionDate && block.timestamp <= executionDate + effectivePeriod, "Effective period not valid.");
        auditStatus = true;
        emit ConductAudit();
    }

    function createJointInvention() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > executionDate && block.timestamp <= executionDate + effectivePeriod, "Effective period not valid.");
        jointInventions = true;
        // Grant non-exclusive, royalty-free, global license to both parties
        emit CreateJointInvention();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < executionDate + effectivePeriod - terminationNoticePeriod && block.timestamp > firstSaleDate + 12 months, "Termination notice period not valid.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice date not recorded.");
        require(block.timestamp < executionDate + effectivePeriod, "Effective period ended.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit TerminateAgreement();
        emit StateTransition(State.active, State.terminated);
    }

    function grantTrademarkLicense() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(!trademarkLicenseGranted, "Trademark license already granted.");
        trademarkLicenseGranted = true;
        // Grant trademark license to partyA
        emit GrantTrademarkLicense();
    }

    function transferBiologicsLicense() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= terminationDate + 30 days, "Biologics license transfer period ended.");
        biologicsLicense = partyA;
        emit TransferBiologicsLicense();
    }

    function handleInventory(string memory inventoryDecision, uint inventoryQuantity) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= terminationDate + 45 days, "Inventory handling period ended.");
        if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256(abi.encodePacked("sell"))) {
            // Allow partyB to continue sales for 45 days
            // After 45 days, update inventoryStatus to "expired"
        } else if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256(abi.encodePacked("transfer"))) {
            safeTransfer(payable(partyA), inventoryQuantity * costPrice);
            // Update inventoryStatus to "transferred"
        }
        emit HandleInventory();
    }

    function poachEmployee(bool isHiredEmployee_) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= executionDate + 8 years, "Poach employee period ended.");
        require(isHiredEmployee_, "Employee not hired.");
        uint violationDate = block.timestamp;
        // Update violationDetails to "Violation of no-poach clause"
        currentState = State.violated;
        emit PoachEmployee();
        emit StateTransition(State.active, State.violated);
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

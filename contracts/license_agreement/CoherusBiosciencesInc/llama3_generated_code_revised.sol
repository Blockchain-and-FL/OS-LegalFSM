pragma solidity ^0.8.0;

contract Agreement {
    enum State { drafted, active, terminated, violated }
    State public currentState;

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

    event sign_agreement();
    event record_first_sale();
    event check_market_share();
    event check_remedy_period();
    event sell_competitive_product();
    event control_change();
    event pay_royalty();
    event conduct_audit();
    event create_joint_invention();
    event grant_trademark_license();
    event notify_termination();
    event terminate_agreement();
    event transfer_biologics_license();
    event handle_inventory();
    event poach_employee();
    event StateTransition(State, State);

    constructor() {
        partyA = payable(address(uint160(uint256(keccak256(abi.encodePacked("Bioeq IP AG"))))));
        partyB = payable(address(uint160(uint256(keccak256(abi.encodePacked("Coherus BioSciences, Inc."))))));
        executionDate = 1572643200; // 2019-11-02
        effectivePeriod = 1825 days; // 5 years
        marketShareRequirement = 20;
        royaltyRatePreSale = 10;
        royaltyRatePostSale = 15;
        costPrice = 500;
        currentState = State.drafted;
    }

    function signAgreement() public {
        require(currentState == State.drafted, "Invalid state transition.");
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
        emit sign_agreement();
        emit StateTransition(State.drafted, State.active);
        currentState = State.active;
    }

    function recordFirstSale() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= executionDate + effectivePeriod, "First sale date is out of effective period.");
        firstSaleDate = block.timestamp;
        emit record_first_sale();
    }

    function checkMarketShare(uint marketShare) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > firstSaleDate, "Market share check is before first sale date.");
        if (marketShare < marketShareRequirement && remedyDate != 0) {
            remedyDate = block.timestamp;
        } else {
            marketShareAchieved = true;
        }
        emit check_market_share();
    }

    function checkRemedyPeriod(uint marketShare) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > remedyDate + 90 days, "Remedy period is not over.");
        require(marketShare < marketShareRequirement, "Market share is not below requirement.");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit check_remedy_period();
        emit StateTransition(State.active, State.terminated);
        currentState = State.terminated;
    }

    function sellCompetitiveProduct() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        competitiveProductSold = true;
        terminationDate = block.timestamp;
        isTerminated = true;
        emit sell_competitive_product();
        emit StateTransition(State.active, State.terminated);
        currentState = State.terminated;
    }

    function changeControl(bool controlChanged, bool isCompetitor) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(controlChanged, "Control change is not true.");
        require(isCompetitor, "Is competitor is not true.");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit control_change();
        emit StateTransition(State.active, State.terminated);
        currentState = State.terminated;
    }

    function payRoyalty(uint saleAmount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > executionDate, "Royalty payment is before execution date.");
        if (firstSaleDate == 0) {
            firstSaleDate = block.timestamp;
            uint royalty = saleAmount * royaltyRatePreSale / 100;
            transferTo(payable(partyA), royalty);
        } else {
            uint royalty = saleAmount * royaltyRatePostSale / 100;
            transferTo(payable(partyA), royalty);
        }
        emit pay_royalty();
    }

    function conductAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > executionDate, "Audit is before execution date.");
        require(block.timestamp <= executionDate + effectivePeriod, "Audit is out of effective period.");
        auditStatus = true;
        emit conduct_audit();
    }

    function createJointInvention() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > executionDate, "Joint invention is before execution date.");
        require(block.timestamp <= executionDate + effectivePeriod, "Joint invention is out of effective period.");
        jointInventions = true;
        // Grant non-exclusive, royalty-free, global license to both parties
        emit create_joint_invention();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < executionDate + effectivePeriod - terminationNoticePeriod, "Termination notice is out of time.");
        require(block.timestamp > firstSaleDate + 12 * 30 days, "Termination notice is before 12 months of first sale date.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < executionDate + effectivePeriod, "Termination is out of effective period.");
        require(terminationNoticeDate != 0, "Termination notice is not sent.");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
        currentState = State.terminated;
    }

    function grantTrademarkLicense() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(!trademarkLicenseGranted, "Trademark license is already granted.");
        trademarkLicenseGranted = true;
        // Grant trademark license to partyA
        emit grant_trademark_license();
    }

    function transferBiologicsLicense() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= terminationDate + 30 days, "Biologics license transfer is out of time.");
        biologicsLicense = partyA;
        emit transfer_biologics_license();
    }

    function handleInventory(string memory inventoryDecision, uint inventoryQuantity) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= terminationDate + 45 days, "Inventory handling is out of time.");
        if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256(abi.encodePacked("sell"))) {
            // Allow partyB to continue sales for 45 days
            // After 45 days, update inventoryStatus to "expired"
        } else if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256(abi.encodePacked("transfer"))) {
            transferTo(payable(partyA), inventoryQuantity * costPrice);
            // Update inventoryStatus to "transferred"
        }
        emit handle_inventory();
    }

    function poachEmployee(bool isHiredEmployee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= executionDate + 8 * 365 days, "Poach employee is out of 8 years.");
        require(isHiredEmployee, "Is hired employee is not true.");
        uint violationDate = block.timestamp;
        // Update violationDetails to "Violation of no-poach clause"
        emit poach_employee();
        emit StateTransition(State.active, State.violated);
        currentState = State.violated;
    }

    function transferTo(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

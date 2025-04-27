pragma solidity ^0.8.0;

enum State { draft, active, terminated, violated }

contract Agreement {

    // Parties involved
    struct Party {
        string name;
        address wallet;
        bool signed;
    }
    Party public partyA;
    Party public partyB;

    // Dates and periods
    uint256 public executionDate;
    uint256 public signDate;
    uint256 public endDate;
    uint256 public effectivePeriod;
    uint256 public terminationNoticePeriod = 18 * 30 days; // Approximation
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;

    // Contract status
    State public currentState;
    bool public isTerminated;

    // Market share conditions
    uint256 public marketShareRequirement = 20; // Percentage
    bool public marketShareAchieved;
    uint256 public remedyDate;

    // Competitive product and control change
    bool public competitiveProductSold;
    bool public controlChange;
    bool public isCompetitor;

    // IP and licenses
    string public IPRights;
    bool public transferStatus;
    bool public auditStatus;

    // Royalties
    uint256 public royaltyRatePreSale = 10; // Percentage
    uint256 public royaltyRatePostSale = 15; // Percentage
    uint256 public firstSaleDate;

    // Other clauses
    bool public minimumResourceCommitment;
    bool public jointInventions;
    bool public trademarkLicenseGranted;
    address public biologicsLicense;

    // Inventory and cost
    uint256 public costPrice = 500;
    string public inventoryStatus;

    uint256 public violationDate;
    string public violationDetails;

    // Events
    event StateTransition(State from, State to);
    event sign_agreement();
    event record_first_sale();
    event check_market_share();
    event check_remedy_period();
    event sell_competitive_product();
    event change_control();
    event pay_royalty();
    event conduct_audit();
    event create_joint_invention();
    event grant_trademark_license();
    event notify_termination();
    event terminate_agreement();
    event transfer_biologics_license();
    event handle_inventory();
    event poach_employee();
    event make_payment();


    constructor(address _partyAAddress, address _partyBAddress) {
        partyA.name = "Bioeq IP AG";
        partyB.name = "Coherus BioSciences, Inc.";
        partyA.wallet = _partyAAddress;
        partyB.wallet = _partyBAddress;
        executionDate = 1572668800; // "2019-11-02"
        effectivePeriod = 5 * 365 days;
        IPRights = partyA.name;
        biologicsLicense = partyB.wallet;
        minimumResourceCommitment = true;
        currentState = State.draft;
    }


    // Safe transfer function
    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

    // FSM Transitions

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            signDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function recordFirstSale() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= endDate, "Effective period passed.");
        require(firstSaleDate == 0, "First sale already recorded.");

        firstSaleDate = block.timestamp;
        emit record_first_sale();
    }

    function checkMarketShare(uint256 marketShare) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(firstSaleDate != 0, "First sale not recorded yet.");

        if (marketShare < marketShareRequirement && remedyDate == 0) {
            remedyDate = block.timestamp;
        } else {
            marketShareAchieved = true;
        }
        emit check_market_share();
    }

    function checkRemedyPeriod(uint256 marketShare) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(remedyDate != 0 && block.timestamp >= remedyDate + 3 * 30 days , "Remedy period not passed."); // Approximation for 3 months
        require(marketShare < marketShareRequirement, "Market share requirement met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit check_remedy_period();
    }

    function sellCompetitiveProduct(bool competitiveProductSoldInput) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(competitiveProductSoldInput == true, "Competitive product not sold.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit sell_competitive_product();

    }

    function changeControl(bool controlChanged, bool isCompetitorInput) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(controlChanged == true && isCompetitorInput == true, "Control not changed or not a competitor.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit change_control();

    }


    function payRoyalty(uint256 saleAmount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp >= executionDate, "Execution date not reached.");

        uint256 royalty;
        if (firstSaleDate == 0) {
            firstSaleDate = block.timestamp;
            royalty = (saleAmount * royaltyRatePreSale) / 100;
        } else {
            royalty = (saleAmount * royaltyRatePostSale) / 100;
        }
        safeTransfer(payable(partyA.wallet), royalty);
        emit pay_royalty();
    }

    function conductAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp >= executionDate && block.timestamp <= endDate, "Outside the valid period for audit.");

        auditStatus = true;
        emit conduct_audit();

    }

    function createJointInvention() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp >= executionDate && block.timestamp <= endDate, "Outside the valid period for joint invention.");

        jointInventions = true;
        // Grant non-exclusive, royalty-free, global license to both parties (implementation omitted as it's outside the scope of this example)
        emit create_joint_invention();
    }

    function grantTrademarkLicense() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(isTerminated == true && trademarkLicenseGranted == false, "Agreement not terminated or trademark license already granted.");

        trademarkLicenseGranted = true;
        // Grant trademark license to partyA (implementation omitted as it's outside the scope of this example)
        emit grant_trademark_license();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= endDate - terminationNoticePeriod && (firstSaleDate != 0 && block.timestamp >= firstSaleDate + 12 * 30 days), "Outside the valid period for termination notice."); // Approximation for 12 months


        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Outside the valid period for termination or termination notice not given.");


        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit terminate_agreement();

    }


    function transferBiologicsLicense() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= terminationDate + 30 days, "Outside the valid period for biologics license transfer.");

        biologicsLicense = partyA.wallet;
        emit transfer_biologics_license();
    }


    function handleInventory(string memory inventoryDecision, uint256 inventoryQuantity) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= terminationDate + 45 days, "Outside the valid period for inventory handling.");



        if (keccak256(bytes(inventoryDecision)) == keccak256(bytes("sell"))) {
            // Allow partyB to continue sales for 45 days (implementation omitted)
            if (block.timestamp > terminationDate + 45 days){
                inventoryStatus = "expired";
            }

        } else if (keccak256(bytes(inventoryDecision)) == keccak256(bytes("transfer"))) {
            safeTransfer(payable(partyA.wallet), inventoryQuantity * costPrice);
            inventoryStatus = "transferred";
        }
        emit handle_inventory();
    }

    function poachEmployee(bool isHiredEmployee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= executionDate + 8 * 365 days && isHiredEmployee == true, "Outside the valid period for no-poach clause or employee not hired.");


        violationDate = block.timestamp;
        violationDetails = "Violation of no-poach clause";
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit poach_employee();
    }


}
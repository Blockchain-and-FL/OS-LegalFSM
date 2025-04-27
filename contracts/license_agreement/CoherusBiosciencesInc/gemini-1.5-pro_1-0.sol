pragma solidity ^0.8.0;

contract BioeqCoherusAgreement {

    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }
    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public signDate;
    uint256 public endDate;
    uint256 public effectivePeriod;
    bool public isTerminated;
    uint256 public terminationNoticePeriod = 18 * 30 days; // Approximation
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public marketShareRequirement = 20;
    bool public marketShareAchieved;
    bool public competitiveProductSold;
    bool public controlChange;
    bool public isCompetitor;
    string public IPRights;
    bool public transferStatus;
    bool public auditStatus;
    uint256 public royaltyRatePreSale = 10;
    uint256 public royaltyRatePostSale = 15;
    uint256 public firstSaleDate;
    bool public minimumResourceCommitment;
    bool public jointInventions;
    bool public trademarkLicenseGranted;
    string public biologicsLicense;  // Storing party name instead of address for simplicity in this example. Better to use enum in real-world scenarios.
    uint256 public costPrice = 500;
    uint256 public remedyDate;
    string public inventoryStatus; // To track the inventory status
    uint public violationDate; //To record the violation date
    string public violationDetails;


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
    event make_payment(); // Placeholder for consistency



    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA.name = "Bioeq IP AG";
        partyB.name = "Coherus BioSciences, Inc.";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;

        executionDate = 1572652800; // "2019-11-02"
        effectivePeriod = 5 * 365 days;
        IPRights = partyA.name;
        biologicsLicense = partyB.name;
        minimumResourceCommitment = true;
        currentState = State.draft;
    }


    function safeTransfer(address payable _to, uint256 _amount) internal {  // Demonstrative function
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

    // ===== FSM Transitions =====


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
        require(firstSaleDate == 0, "First sale date already recorded.");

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
        require(remedyDate != 0 && block.timestamp >= remedyDate + 3 * 30 days , "Remedy period not passed."); //Appox. 3 month
        require(marketShare < marketShareRequirement, "Market Share requirements met");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit check_remedy_period();
        emit StateTransition(State.active, State.terminated);

    }


    function sellCompetitiveProduct(bool competitiveProductSoldInput) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(competitiveProductSoldInput == true, "Competitive product not sold.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit sell_competitive_product();
        emit StateTransition(State.active, State.terminated);


    }

    function changeControl(bool controlChanged, bool isCompetitorInput) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(controlChanged && isCompetitorInput, "Control was not changed to a competitor.");


        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit change_control();
        emit StateTransition(State.active, State.terminated);


    }


    function payRoyalty(uint256 saleAmount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp >= executionDate, "Agreement execution date must have occurred.");

        uint256 royalty;
        if (firstSaleDate == 0) {
            firstSaleDate = block.timestamp;
            royalty = (saleAmount * royaltyRatePreSale) / 100;
        } else {
            royalty = (saleAmount * royaltyRatePostSale) / 100;
        }
        safeTransfer(partyA.wallet, royalty);  // Demonstrative transfer
        emit pay_royalty();
    }

    function conductAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp >= executionDate && block.timestamp <= endDate, "Outside of allowed period for audit.");

        auditStatus = true;
        emit conduct_audit();
    }


    function createJointInvention() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp >= executionDate && block.timestamp <= endDate, "Outside allowed period for joint invention.");


        jointInventions = true;
         // Granting non-exclusive, royalty-free, global license is implied, as explicit logic for licenses is beyond the scope of this example.
        emit create_joint_invention();

    }

    function grantTrademarkLicense() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(isTerminated && !trademarkLicenseGranted, "Conditions not met for trademark license.");

        trademarkLicenseGranted = true; // Granting trademark license is implied
        emit grant_trademark_license();

    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= endDate - terminationNoticePeriod  && ( firstSaleDate !=0 && block.timestamp >= firstSaleDate + 12*30 days),  "Outside allowed period for termination notice.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();

    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        // Assuming anyone can call this function if the conditions hold.  In real world you might need more restriction access.
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Conditions not met for termination.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function transferBiologicsLicense() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(terminationDate != 0 && block.timestamp <= terminationDate + 30 days, "Outside timeframe for transfer.");

        biologicsLicense = partyA.name;
        emit transfer_biologics_license();
    }


    function handleInventory(string memory inventoryDecision, uint256 inventoryQuantity) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(terminationDate !=0 && block.timestamp <= terminationDate + 45 days, "Not within allowed timeframe for managing inventory.");
         // Demonstrating if within time window. You can track start and endTime separately
        

        if (keccak256(bytes(inventoryDecision)) == keccak256(bytes("sell"))) {
            // PartyB is allowed to continue sales, but it ends at terminationDate + 45 days
            if(block.timestamp > terminationDate + 45 days) {
               inventoryStatus = "expired";
            }


        } else if (keccak256(bytes(inventoryDecision)) == keccak256(bytes("transfer"))) {
             uint256 transferAmount = inventoryQuantity * costPrice;
             safeTransfer(partyA.wallet, transferAmount); // Demonstrative transfer
            inventoryStatus = "transferred";


        }
        emit handle_inventory();
    }


    function poachEmployee(bool isHiredEmployee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= executionDate + 8 * 365 days && isHiredEmployee, "Outside allowed timeframe for poaching or employee was not hired." );

        violationDate = block.timestamp;
        violationDetails = "Violation of no-poach clause";
        currentState = State.violated;  //State update
        emit poach_employee();
        emit StateTransition(State.active, State.violated);

    }



}
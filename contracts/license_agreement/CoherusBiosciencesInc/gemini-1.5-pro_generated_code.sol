pragma solidity ^0.8.0;

contract BioeqCoherusAgreement {
    enum State { drafted, active, terminated, violated }

    // Contract Parties
    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    // Contract Dates and Periods
    uint256 public executionDate;
    uint256 public signDate;
    uint256 public endDate;
    uint256 public effectivePeriod;
    uint256 public terminationNoticePeriod = 18 * 30 days; // Approximation
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;

    // Contract Terms
    uint256 public marketShareRequirement = 20; // Percentage
    bool public marketShareAchieved;
    uint256 public remedyDate;
    bool public competitiveProductSold;
    bool public controlChange;
    bool public isCompetitor;
    string public IPRights;
    bool public transferStatus;
    bool public auditStatus;
    uint256 public royaltyRatePreSale = 10; // Percentage
    uint256 public royaltyRatePostSale = 15; // Percentage
    uint256 public firstSaleDate;
    bool public minimumResourceCommitment = true;
    bool public jointInventions;
    bool public trademarkLicenseGranted;
    address public biologicsLicense;
    uint256 public costPrice = 500;
    bool public isTerminated;

    uint256 public violationDate;
    string public violationDetails;



    State public currentState;

    // Events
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
    event terminate_by_licensee();
    event notify_termination();
    event terminate_agreement();
    event transfer_biologics_license();
    event handle_inventory();
    event poach_employee();
    event StateTransition(State from, State to);


    constructor() {
        partyA.name = "Bioeq IP AG";
        partyB.name = "Coherus BioSciences, Inc.";
        executionDate = 1572652800; // "2019-11-02"
        effectivePeriod = 5 * 365 days;
        IPRights = partyA.name;
        biologicsLicense = partyB.wallet;// initializing biologicsLicense to partyB
        currentState = State.drafted;
    }

     function transferTo(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

    function setPartyAWallet(address payable _wallet) public {
        require(msg.sender == address(this),"Only contract");
        partyA.wallet = _wallet;
    }
     function setPartyBWallet(address payable _wallet) public {
        require(msg.sender == address(this),"Only contract");
        partyB.wallet = _wallet;
    }

    // Function for the "drafted" state
    function signAgreement() public {
        require(currentState == State.drafted, "Invalid state transition.");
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
            emit StateTransition(State.drafted, State.active);

        }
        emit sign_agreement();
    }

    //Functions for "Active" State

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
        require(firstSaleDate != 0, "First sale has not occurred yet.");

        if (marketShare < marketShareRequirement && remedyDate != 0) {
            remedyDate = block.timestamp;
        } else {
            marketShareAchieved = true;
        }

        emit check_market_share();
    }


    function checkRemedyPeriod(uint256 marketShare) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(remedyDate != 0, "Remedy date not  recorded.");
        require(block.timestamp >= remedyDate + 3 * 30 days, "3 months remedy period has not yet passed.");

        if (marketShare < marketShareRequirement) {
            terminationDate = block.timestamp;
            isTerminated = true;
            currentState = State.terminated;
            emit StateTransition(State.active, State.terminated);
        }
        emit check_remedy_period();

    }



    function sellCompetitiveProduct() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(competitiveProductSold,"Competitive product not sold");

         isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit sell_competitive_product();

    }


    function controlChangeTrigger(bool _controlChange, bool _isCompetitor) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(_controlChange && _isCompetitor, "Conditions for control change termination not met.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit control_change();

    }

    function payRoyalty(uint256 saleAmount) public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp >= executionDate, "Agreement not yet executed.");

        uint256 royalty;

        if (firstSaleDate == 0) {
            firstSaleDate = block.timestamp;
            royalty = (saleAmount * royaltyRatePreSale) / 100;
        } else {
            royalty = (saleAmount * royaltyRatePostSale) / 100;
        }
        transferTo(partyA.wallet, royalty);
        emit pay_royalty();

    }

    function conductAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp >= executionDate && block.timestamp <= endDate, "Outside the valid audit period.");

        auditStatus = true;
        emit conduct_audit();
    }

    function createJointInvention() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp >= executionDate && block.timestamp <= endDate, "Outside the valid period for joint inventions.");
        jointInventions = true;
        emit create_joint_invention();
    }

//Terminated functions

    function grantTrademarkLicense() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
         require(isTerminated && !trademarkLicenseGranted, "Conditions not met for trademark license grant.");
        trademarkLicenseGranted = true;
        emit grant_trademark_license();


    }

// Active state

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(firstSaleDate + 365 days <= block.timestamp,"12 Months have not passed since first sale");
        require(block.timestamp <= endDate - terminationNoticePeriod,"Outside the valid notification period.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }


    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Conditions not met for termination.");
        terminationDate = block.timestamp;
        isTerminated = true;
         currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit terminate_agreement();
    }

// terminated state

    function transferBiologicsLicense() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(terminationDate != 0 && block.timestamp <= terminationDate + 30 days, "Outside the valid transfer period.");
        biologicsLicense = partyA.wallet;
        emit transfer_biologics_license();
    }

    function handleInventory(string memory inventoryDecision, uint inventoryQuantity) public payable {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(terminationDate != 0 && block.timestamp <= terminationDate + 45 days, "Outside the valid inventory handling period.");

        if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256(abi.encodePacked("sell"))) {

        } else if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256(abi.encodePacked("transfer"))) {
            transferTo(partyA.wallet, inventoryQuantity * costPrice);
        }
        emit handle_inventory();
    }

// Active state

     function poachEmployee(bool isHiredEmployee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= executionDate + 8 * 365 days && isHiredEmployee, "Conditions for poaching violation not met.");
        violationDate = block.timestamp;
        violationDetails = "Violation of no-poach clause";
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit poach_employee();

    }
}
pragma solidity ^0.8.0;

contract BioamberCargillAgreement {

    enum State { draft, active, violated, expired, terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
        string license;
        bool consent;
        bool commercialLicense;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public effectivePeriod;
    bool public isTerminated;
    uint256 public terminationDate;
    bool public isRenewed;
    uint256 public renewPeriod;
    string public governingLaw;
    string public violationDetails;
    uint256 public violationDate;
    string public biocatalyst;
    uint256 public nextAuditDate;
    string public auditStatus;


    bool public milestone3Achieved;
    bool public milestone3PaymentStatus;
    uint256 public fund3;
    bool public partyBResearchGranted;

    // Events for state transitions and other important actions
    event StateTransition(State from, State to);
    event sign_agreement();
    event contract_renewal_check();
    event evaluate_biocatalysts();
    event grant_license_for_B();
    event grant_license_for_A();
    event grant_assignment();
    event attempt_assignment();
    event milestone_payment();
    event grant_research_license();
    event grant_commercial_license();
    event audit_right();


    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA.name = "Bioamber";
        partyB.name = "Cargill";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        effectivePeriod = 4 * 365 days;
        governingLaw = "Minnesota, USA";
        auditStatus = "inactive";
        currentState = State.draft;  // Initial state
        executionDate = block.timestamp + 15 days; // Stand-in for "2010-04-15" since we can't set past dates
                                                   // Add 15 days just as a buffer for testing
        
    }


    modifier onlyParty(address _party) {
        require(_party == partyA.wallet || _party == partyB.wallet, "Unauthorized party.");
        _;
    }

    function safeTransfer(address payable _to, uint256 _amount) internal {
         (bool success, ) = _to.call{value: _amount}("");
         require(success, "Transfer failed.");
     }

    function signAgreement() public onlyParty(msg.sender) {
        require(currentState == State.draft, "Invalid state transition.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            currentState = State.active;
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextAuditDate = executionDate + 365 days;
        }
        emit sign_agreement();
        emit StateTransition(State.draft, currentState); // Emit after state update
    }

    function contractRenewalCheck(bool renewDecision, uint256 _renewPeriod) public onlyParty(msg.sender) {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate, "Contract already expired.");
        require(!isTerminated, "Contract is terminated.");

        if (renewDecision) {
            isRenewed = true;
            endDate = endDate + _renewPeriod; // No renewPeriod predefined, use parameter
        } else {
            currentState = State.expired;
            terminationDate = block.timestamp;
            isTerminated = true;
        }
        emit contract_renewal_check();
        emit StateTransition(State.active, currentState); 
    }


    function evaluateBiocatalysts(string memory _biocatalyst) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");

        if (keccak256(abi.encodePacked(_biocatalyst)) != keccak256(abi.encodePacked("E. coli"))) {  // Secure string comparison
            currentState = State.violated;
            violationDetails = "Attempted development of non-E. coli biocatalyst";
            violationDate = block.timestamp;
            isTerminated = true;
        }
         emit evaluate_biocatalysts();
        emit StateTransition(State.active, currentState);
    }

    function grantLicenseForB() public {
         require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");

       partyB.license = "exclusive, worldwide, royalty-free";
        emit grant_license_for_B();
    }

    function grantLicenseForA() public {
         require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        partyA.license = "exclusive, royalty-free";

         emit grant_license_for_A();

    }

    function grantAssignment() public onlyParty(msg.sender) {
        require(currentState == State.active, "Invalid state transition.");

        if (msg.sender == partyA.wallet) {
            partyB.consent = true;
        } else if (msg.sender == partyB.wallet) {
            partyA.consent = true;
        }
         emit grant_assignment();
    }

    function attemptAssignment() public onlyParty(msg.sender) {
        require(currentState == State.active, "Invalid state transition.");

        if (msg.sender == partyA.wallet) {
            require(!partyA.consent, "Party already consented.");  // Using the current party's consent
        } else if (msg.sender == partyB.wallet) {
            require(!partyB.consent, "Party already consented."); // Using the current party's consent

        }

        currentState = State.violated;
        violationDetails = "Attempted assignment without consent";
        violationDate = block.timestamp;
        isTerminated = true;

           emit attempt_assignment();
         emit StateTransition(State.active, currentState);
    }


    function milestonePayment(bool _milestone3Achieved, uint256 _fund3) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(_milestone3Achieved, "Milestone 3 not achieved.");

        milestone3PaymentStatus = true;
        milestone3Achieved = true;
        fund3 = _fund3;
        safeTransfer(payable(partyA.wallet), _fund3);  // fund3 is amount


        emit milestone_payment();
    }

    function grantResearchLicense() public {
         require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!milestone3Achieved || isTerminated, "Cannot grant research license, wrong consitions.");

         partyBResearchGranted = true;
        emit grant_research_license();
    }



    function grantCommercialLicense() public {
         require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

         partyB.commercialLicense = true;

        emit grant_commercial_license();
    }

    function auditRight() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp > nextAuditDate, "Not time for audit.");

        nextAuditDate = nextAuditDate + 365 days;
        auditStatus = "completed";

        emit audit_right();

    }
}
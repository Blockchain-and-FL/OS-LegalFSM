pragma solidity ^0.8.0;

contract BioamberCargillAgreement {

    enum State { draft, active, expired, violated, terminated }
    State public currentState;

    struct Party {
        string name;
        bool signed;
        string license;
        bool consent;
        address payable wallet; // Added wallet address for payments
        bool commercialLicense; // Added for commercial license tracking
        bool researchGranted; // Added to track research license granting

    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public effectivePeriod;
    uint256 public endDate;
    bool public isTerminated;
    uint256 public terminationDate;
    bool public isRenewed;
    uint256 public renewPeriod;
    string public governingLaw;
    string public violationDetails;
    uint256 public violationDate;
    string public biocatalyst;
    uint256 public nextAuditDate;
    bool public milestone3Achieved;
    string public auditStatus;


    // Milestone payment tracking
    bool public milestone3PaymentStatus;
    
    // Event definitions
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
    event StateTransition(State from, State to);



    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA.name = "Bioamber";
        partyB.name = "Cargill";
        partyA.wallet = _partyAWallet; // Initialize wallets
        partyB.wallet = _partyBWallet;
        effectivePeriod = 4 * 365 days;
        renewPeriod = 12 * 30 days;
        governingLaw = "Minnesota, USA";
        auditStatus = "inactive";
        currentState = State.draft; // Initial state


    }



    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        } else {
            revert("Unauthorized party.");
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextAuditDate = executionDate + 365 days;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);

        }

        emit sign_agreement();
    }

    function contractRenewalCheck(bool renewDecision) public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate && !isTerminated, "Contract already terminated or expired.");

        if (renewDecision) {
            isRenewed = true;
            endDate = endDate + renewPeriod;    
        } else {
            currentState = State.expired;
            terminationDate = block.timestamp;
            isTerminated = true;
            emit StateTransition(State.active, State.expired);

        }
        emit contract_renewal_check();
    }



    function evaluateBiocatalysts(string memory _biocatalyst) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");        
        if (keccak256(abi.encode(_biocatalyst)) != keccak256(abi.encode("E. coli"))) {
             violationDetails = "Attempted development of non-E. coli biocatalyst";
            violationDate = block.timestamp;
            isTerminated = true;
            currentState = State.violated;
            emit StateTransition(State.active, State.violated);
        }
        emit evaluate_biocatalysts();


    }


    function grantLicenseForB() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        partyB.license = "exclusive, worldwide, royalty-free";
        emit grant_license_for_B();
    }

    function grantLicenseForA() public {
        require(currentState ==.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        partyA.license = "exclusive, royalty-free";
        emit grant_license_for_A();
    }


    function grantAssignment() public {
        require(currentState == State.active, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyB.consent = true;
        } else if (msg.sender == partyB.wallet) {
            partyA.consent = true;
        } else {
             revert("Unauthorized party.");
        }
        emit grant_assignment();

    }

    function attemptAssignment() public {
        require(currentState == State.active, "Invalid state transition.");
         if (msg.sender == partyA.wallet && !partyA.consent) {
            violationDetails = "Attempted assignment without consent";
            violationDate = block.timestamp;
            isTerminated = true;
            currentState = State.violated;
            emit StateTransition(State.active, State.violated);

        } else if (msg.sender == partyB.wallet &! partyB.consent){
            violationDetails = "Attempted assignment without consent";
            violationDate = block.timestamp;
            isTerminated = true;
            currentState = State.violated;
            emit StateTransition(State.active, State.violated);

        }  else {
            revert("Unauthorized party or consent already given.");

        }

        emit attempt_assignment();
    }




 function milestonePayment(bool _milestone3Achieved, uint256 fund3) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(_milestone3Achieved, "Milestone 3 not achieved.");

        milestone3PaymentStatus = true;
        milestone3Achieved = _milestone3Achieved;
        safeTransfer(partyA.wallet, fund3);


        emit milestone_payment();
    }

    function grantResearchLicense() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!milestone3Achieved || isTerminated, "Cannot grant research license if milestone 3 is achieved and contract is not terminated.");

        partyB.researchGranted = true;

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
        require(block.timestamp > nextAuditDate, "Next audit date not reached.");

        nextAuditDate = nextAuditDate + 365 days;
        auditStatus = "completed";
        emit audit_right();
    }




    // Helper function for safe transfers
    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}
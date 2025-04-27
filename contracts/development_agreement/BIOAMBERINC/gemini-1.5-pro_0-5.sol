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
        bool researchGranted; // Added to track research license grant status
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
    bool public milestone3PaymentStatus; // Added for milestone payment tracking
    uint256 public amount; // Placeholder for milestone payment amount. Should be initialized.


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
    event make_payment();


    constructor(address payable _partyAWallet, address payable _partyBWallet, uint256 _amount) {
        partyA.name = "Bioamber";
        partyB.name = "Cargill";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        amount = _amount; // Initialize payment amount

        effectivePeriod = 4 * 365 days;
        renewPeriod = 12 * 30 days;
        governingLaw = "Minnesota, USA";
        auditStatus = "inactive";
        currentState = State.draft;
    }



    function safeTransfer(address payable _to, uint256 _value) internal {
        (bool success, ) = _to.call{value: _value}("");
        require(success, "Transfer failed.");
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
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

        if (keccak256(bytes(_biocatalyst)) != keccak256(bytes("E. coli"))) {
            currentState = State.violated;
            violationDetails = "Attempted development of non-E. coli biocatalyst";
            violationDate = block.timestamp;
            isTerminated = true;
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
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        partyA.license = "exclusive, royalty-free";
        emit grant_license_for_A();
    }


    function grantAssignment() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyB.consent = true;
        } else {
            partyA.consent = true;
        }
        emit grant_assignment();
    }

    function attemptAssignment() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        bool consent = (msg.sender == partyA.wallet) ? partyA.consent : partyB.consent;

        if (!consent) {
            currentState = State.violated;
            violationDetails = "Attempted assignment without consent";
            violationDate = block.timestamp;
            isTerminated = true;
            emit StateTransition(State.active, State.violated);
        }
        emit attempt_assignment();
    }


    function milestonePayment(bool _milestone3Achieved) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(_milestone3Achieved, "Milestone 3 not achieved.");

        milestone3PaymentStatus = true;
        milestone3Achieved = _milestone3Achieved;
        safeTransfer(payable(partyA.wallet), amount); // Transfer pre-defined amount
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
}
pragma solidity ^0.8.0;

contract BioamberCargillAgreement {
    enum State { draft, active, expired, violated, terminated }
    enum Party { partyA, partyB }
    State public currentState;

    address public partyA;
    address public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    string public partyALicense;
    string public partyBLicense;
    bool public partyAConsent;
    bool public partyBConsent;
    uint public executionDate;
    uint public endDate;
    uint public effectivePeriod;
    bool public isTerminated;
    uint public terminationDate;
    bool public isRenewed;
    uint public renewPeriod;
    string public governingLaw;
    string public violationDetails;
    uint public violationDate;
    string public biocatalyst;
    uint public nextAuditDate;
    string public auditStatus;
    bool public milestone3PaymentStatus;
    bool public partyBResearchGranted;
    bool public partyBCommercialLicense;

    constructor() {
        partyAName = "Bioamber";
        partyBName = "Cargill";
        partyASigned = false;
        partyBSigned = false;
        partyALicense = "";
        partyBLicense = "";
        partyAConsent = false;
        partyBConsent = false;
        executionDate = 0;
        effectivePeriod = 4 * 365 days;
        isTerminated = false;
        terminationDate = 0;
        isRenewed = false;
        renewPeriod = 12 * 30 days;
        governingLaw = "Minnesota, USA";
        violationDetails = "";
        violationDate = 0;
        biocatalyst = "";
        nextAuditDate = 0;
        auditStatus = "inactive";
        milestone3PaymentStatus = false;
        partyBResearchGranted = false;
        partyBCommercialLicense = false;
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
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextAuditDate = executionDate + 365 days;
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck(bool renewDecision, uint renewPeriod) public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate, "Contract has expired.");
        require(!isTerminated, "Contract is terminated.");
        if (renewDecision) {
            isRenewed = true;
            endDate += renewPeriod;
        } else {
            currentState = State.expired;
            terminationDate = block.timestamp;
            isTerminated = true;
        }
        emit contract_renewal_check();
        emit StateTransition(State.active, currentState);
    }

    function evaluateBiocatalysts(string memory biocatalyst) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(keccak256(abi.encodePacked(biocatalyst)) != keccak256(abi.encodePacked("E. coli")), "Biocatalyst is E. coli");
        violationDetails = "Attempted development of non-E. coli biocatalyst";
        violationDate = block.timestamp;
        isTerminated = true;
        currentState = State.violated;
        emit evaluate_biocatalysts();
        emit StateTransition(State.active, State.violated);
    }

    function grantLicenseForB() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        partyBLicense = "exclusive, worldwide, royalty-free";
        emit grant_license_for_B();
    }

    function grantLicenseForA() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        partyALicense = "exclusive, royalty-free";
        emit grant_license_for_A();
    }

    function grantAssignment() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyBConsent = true;
        } else {
            partyAConsent = true;
        }
        emit grant_assignment();
    }

    function attemptAssignment() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!(msg.sender == partyA ? partyBConsent : partyAConsent), "Assignment without consent");
        violationDetails = "Attempted assignment without consent";
        violationDate = block.timestamp;
        isTerminated = true;
        currentState = State.violated;
        emit attempt_assignment();
        emit StateTransition(State.active, State.violated);
    }

    function milestonePayment(bool milestone3Achieved, uint fund3) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(milestone3Achieved, "Milestone 3 not achieved");
        milestone3PaymentStatus = true;
        safeTransfer(payable(partyA), fund3);
        emit milestone_payment();
    }

    function grantResearchLicense() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(!milestone3PaymentStatus || isTerminated, "Milestone 3 achieved or contract not terminated");
        partyBResearchGranted = true;
        emit grant_research_license();
    }

    function grantCommercialLicense() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        partyBCommercialLicense = true;
        emit grant_commercial_license();
    }

    function auditRight() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > nextAuditDate, "Audit date not reached");
        nextAuditDate += 365 days;
        auditStatus = "completed";
        emit audit_right();
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed");
    }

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
}

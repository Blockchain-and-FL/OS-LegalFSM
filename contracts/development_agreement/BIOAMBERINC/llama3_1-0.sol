pragma solidity ^0.8.0;

contract BioCatalystAgreement {
    // Contract initialization
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    string private partyALicense;
    string private partyBLicense;
    bool private partyAConsent;
    bool private partyBConsent;
    uint private executionDate;
    uint private effectivePeriod;
    uint private endDate;
    bool private isTerminated;
    uint private terminationDate;
    bool private isRenewed;
    uint private renewPeriod;
    string private governingLaw;
    string private violationDetails;
    uint private violationDate;
    string private biocatalyst;
    uint private nextAuditDate;
    bool private milestone3Achieved;
    string private auditStatus;

    // Events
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

    // Enum for states
    enum State { draft, active, expired, violated, terminated }
    State private currentState;

    // Modifier to check if the message sender is authorized
    modifier onlyAuthorized(address actor) {
        require(msg.sender == actor, "Unauthorized party.");
        _;
    }

    // Constructor
    constructor() {
        partyA = payable(msg.sender);
        partyB = payable(address(0)); // Initialize with a default value
        partyASigned = false;
        partyBSigned = false;
        partyALicense = "";
        partyBLicense = "";
        partyAConsent = false;
        partyBConsent = false;
        executionDate = 0;
        effectivePeriod = 4 * 365 days;
        endDate = 0;
        isTerminated = false;
        terminationDate = 0;
        isRenewed = false;
        renewPeriod = 12 * 30 days;
        governingLaw = "Minnesota, USA";
        violationDetails = "";
        violationDate = 0;
        biocatalyst = "";
        nextAuditDate = 0;
        milestone3Achieved = false;
        auditStatus = "inactive";
        currentState = State.draft;
    }

    // Function to sign agreement
    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextAuditDate = executionDate + 365 days;
        }
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
        currentState = State.active;
    }

    // Function to check contract renewal
    function checkRenewal(bool renewDecision, uint _renewPeriod) public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate, "Contract has already expired.");
        require(!isTerminated, "Contract is already terminated.");
        if (renewDecision) {
            isRenewed = true;
            endDate = endDate + _renewPeriod;
        } else {
            currentState = State.expired;
            terminationDate = block.timestamp;
            isTerminated = true;
        }
        emit contract_renewal_check();
        emit StateTransition(State.active, currentState);
    }

    // Function to evaluate biocatalysts
    function evaluateBiocatalysts(string memory _biocatalyst) public onlyAuthorized(partyA) {
        require(currentState == State.active, "Invalid state transition.");
        require(!isEqual(_biocatalyst, "E. coli"), "Biocatalyst is E. coli.");
        violationDetails = "Attempted development of non-E. coli biocatalyst";
        violationDate = block.timestamp;
        isTerminated = true;
        currentState = State.violated;
        emit evaluate_biocatalysts();
        emit StateTransition(State.active, currentState);
    }

    // Function to grant license for B
    function grantLicenseForB() public onlyAuthorized(partyA) {
        require(currentState == State.active, "Invalid state transition.");
        partyBLicense = "exclusive, worldwide, royalty-free";
        emit grant_license_for_B();
    }

    // Function to grant license for A
    function grantLicenseForA() public onlyAuthorized(partyB) {
        require(currentState == State.active, "Invalid state transition.");
        partyALicense = "exclusive, royalty-free";
        emit grant_license_for_A();
    }

    // Function to grant assignment
    function grantAssignment() public {
        require(currentState == State.active, "Invalid state transition.");
        if (msg.sender == partyA) {
            partyBConsent = true;
        } else if (msg.sender == partyB) {
            partyAConsent = true;
        }
        emit grant_assignment();
    }

    // Function to attempt assignment
    function attemptAssignment() public {
        require(currentState == State.active, "Invalid state transition.");
        require(!(msg.sender == partyA && partyAConsent) && !(msg.sender == partyB && partyBConsent), "Assignment without consent.");
        violationDetails = "Attempted assignment without consent";
        violationDate = block.timestamp;
        isTerminated = true;
        currentState = State.violated;
        emit attempt_assignment();
        emit StateTransition(State.active, currentState);
    }

    // Function to make milestone payment
    function makeMilestonePayment(bool _milestone3Achieved, uint _fund3) public onlyAuthorized(partyB) {
        require(currentState == State.active, "Invalid state transition.");
        require(_milestone3Achieved, "Milestone 3 not achieved.");
        milestone3Achieved = _milestone3Achieved;
        safeTransfer(payable(partyA), _fund3);
        emit milestone_payment();
    }

    // Function to grant research license
    function grantResearchLicense() public onlyAuthorized(partyA) {
        require(currentState == State.active, "Invalid state transition.");
        require(!milestone3Achieved || isTerminated, "Milestone 3 achieved or contract terminated.");
        emit grant_research_license();
    }

    // Function to grant commercial license
    function grantCommercialLicense() public onlyAuthorized(partyB) {
        require(currentState == State.active, "Invalid state transition.");
        emit grant_commercial_license();
    }

    // Function to audit right
    function auditRight() public onlyAuthorized(partyA) {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > nextAuditDate, "Audit right not granted.");
        nextAuditDate = nextAuditDate + 365 days;
        auditStatus = "completed";
        emit audit_right();
    }

    // Helper function to check if two strings are equal
    function isEqual(string memory a, string memory b) internal pure returns (bool) {
        return keccak256(abi.encodePacked(a)) == keccak256(abi.encodePacked(b));
    }

    // Helper function to transfer funds safely
    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success,) = recipient.call{value: amount}("");
        require(success, "Failed to transfer funds.");
    }
}

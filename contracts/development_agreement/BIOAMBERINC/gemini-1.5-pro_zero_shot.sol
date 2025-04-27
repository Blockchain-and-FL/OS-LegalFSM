pragma solidity ^0.8.0;

contract Agreement {

    struct Party {
        string name;
        bool signed;
        string license;
        bool consent;
        bool commercialLicense; // Added for commercial license tracking
        bool researchGranted;    // Added for research license granted
    }

    enum State { Draft, Active, Expired, Violated }
    State public currentState;

    Party public partyA;
    Party public partyB;
    uint256 public executionDate;
    uint256 public effectivePeriod = 4 * 365 days;
    uint256 public endDate;
    bool public isTerminated;
    uint256 public terminationDate;
    bool public isRenewed;
    uint256 public renewPeriod = 12 * 30 days;
    string public governingLaw = "Minnesota, USA";
    string public violationDetails;
    uint256 public violationDate;
    string public biocatalyst;
    uint256 public nextAuditDate;
    bool public milestone3Achieved;
    string public auditStatus = "inactive";
    bool public milestone3PaymentStatus;  // Added for milestone payment status tracking



    constructor() {
        partyA.name = "Bioamber";
        partyB.name = "Cargill";
        currentState = State.Draft;
    }


    modifier onlyPartyA() {
        require(msg.sender == address(this), "Only partyA can call this function."); // Placeholder, in a real scenario, use a proper identification mechanism
        _;
    }
    modifier onlyPartyB() {
        require(msg.sender == address(this) , "Only partyB can call this function."); // Placeholder, real scenario use proper identification
        _;
    }


    event StateChanged(State newState);
    event AgreementSigned(address indexed party);
    event ContractRenewalCheck(bool renewed); // Event for renewal check
    event LicenseGranted(address indexed party, string licenseType); //Event for License Granting
    event AssignmentGranted(address indexed party);
    event ViolationOccurred(string violationDetails); // Event for violation
    event MilestonePaymentMade(uint256 amount); // Event for milestone payment
    event ResearchLicenseGranted(); // Event for research license
    event CommercialLicenseGranted();  //Event for Commercial License Granted
    event AuditCompleted(); // Event for audit completion


     // Placeholder for money transfer - adapt for your needs, ensure security and proper checks.
    function transferFunds(address payable _to, uint256 _amount) internal {
        // Implement your secure transfer logic here
        (bool success,) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

    function signAgreement() external {
        require(currentState == State.Draft, "Agreement is not in draft state.");

        if (msg.sender == address(this)) { // Placeholder, needs a proper identification mechanism for parties in production
            partyA.signed = true;
            emit AgreementSigned(address(this)); // Simulate emitting for party A signing
        } else if (msg.sender == address(this)) { // Placeholder
            partyB.signed = true;
            emit AgreementSigned(address(this)); // Simulate emitting for party B signing
        }

        if (partyA.signed && partyB.signed) {
            currentState = State.Active;
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextAuditDate = executionDate + 365 days;
            emit StateChanged(State.Active);
        }
    }

    function contractRenewalCheck(bool renewDecision) external {
        require(currentState == State.Active, "Agreement not active.");
        require(block.timestamp < endDate && !isTerminated, "Agreement already ended or terminated.");

        if (renewDecision) {
            isRenewed = true;
            endDate = endDate + renewPeriod;
            emit ContractRenewalCheck(true);
        } else {
            currentState = State.Expired;
            terminationDate = block.timestamp;
            isTerminated = true;
            emit StateChanged(State.Expired);
        }
    }


    function evaluateBiocatalysts(string memory _biocatalyst) external onlyPartyA {
        require(currentState == State.Active, "Agreement not active.");
        if (keccak256(bytes(_biocatalyst)) != keccak256(bytes("E. coli"))) {
            currentState = State.Violated;
            violationDetails = "Attempted development of non-E. coli biocatalyst";
            violationDate = block.timestamp;
            isTerminated = true;
            emit StateChanged(State.Violated);
            emit ViolationOccurred(violationDetails);
        }
         biocatalyst = _biocatalyst;
    }



    function grantLicenseForB() external onlyPartyA {
        require(currentState == State.Active, "Agreement not active.");
        partyB.license = "exclusive, worldwide, royalty-free";
        emit LicenseGranted(address(this), "license for B");
    }

    function grantLicenseForA() external onlyPartyB {
        require(currentState == State.Active, "Agreement not active.");
        partyA.license = "exclusive, royalty-free";
        emit LicenseGranted(address(this), "license for A");
    }


    function grantAssignment() external {
        require(currentState == State.Active, "Agreement not active.");
        if (msg.sender == address(this)) { // Placeholder - needs proper party identification in production
            partyB.consent = true;
            emit AssignmentGranted(address(this));
        } else if (msg.sender == address(this)) {  // Placeholder
            partyA.consent = true;
            emit AssignmentGranted(address(this));
        }

    }

    function attemptAssignment() external {
        require(currentState == State.Active, "Agreement not active.");
        if (msg.sender == address(this)) {  // Placeholder
            require(!partyA.consent, "Consent already given."); // Party A attempting without consent
        } else if (msg.sender == address(this)) {  // Placeholder
            require(!partyB.consent,  "Consent already given.");// Party B attempting without consent
        }


        currentState = State.Violated;
        violationDetails = "Attempted assignment without consent";
        violationDate = block.timestamp;
        isTerminated = true;
        emit StateChanged(State.Violated);
        emit ViolationOccurred(violationDetails);
    }


    function milestonePayment(bool _milestone3Achieved, uint256 fund3) external onlyPartyB {
        require(currentState == State.Active, "Agreement not active.");
        require(_milestone3Achieved, "Milestone 3 not achieved.");

        milestone3PaymentStatus = true;
        milestone3Achieved = _milestone3Achieved;

        transferFunds(payable(address(this)), fund3); // Placeholder address - replace with partyA's address.
        emit MilestonePaymentMade(fund3);
    }



    function grantResearchLicense() external onlyPartyA {
        require(currentState == State.Active, "Agreement not active.");
        require(!milestone3Achieved || isTerminated, "Cannot grant research license: Milestone 3 achieved or agreement terminated.");
        partyB.researchGranted = true;
        emit ResearchLicenseGranted();
    }


    function grantCommercialLicense() external onlyPartyB {
        require(currentState == State.Active, "Agreement not active.");
        partyB.commercialLicense = true;
        emit CommercialLicenseGranted();
    }

    function auditRight() external onlyPartyA {
        require(currentState == State.Active, "Agreement not active.");
        require(block.timestamp > nextAuditDate,"Audit date not reached" );
        nextAuditDate = nextAuditDate + 365 days;
        auditStatus = "completed";
        emit AuditCompleted();
    }
}
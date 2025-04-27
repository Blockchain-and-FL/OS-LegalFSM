pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address public partyA;
    address public partyB;
    bool public partyASigned;
    bool public partyBSigned;
    string public partyALicense;
    string public partyBLicense;
    bool public partyAConsent;
    bool public partyBConsent;
    uint public executionDate;
    uint public effectivePeriod;
    uint public endDate;
    bool public isTerminated;
    uint public terminationDate;
    bool public isRenewed;
    uint public renewPeriod;
    string public governingLaw;
    string public violationDetails;
    uint public violationDate;
    string public biocatalyst;
    uint public nextAuditDate;
    bool public milestone3Achieved;
    string public auditStatus;

    // Events
    event SignAgreement(address indexed party);
    event ContractRenewalCheck(bool renewDecision);
    event EvaluateBiocatalysts(string biocatalyst);
    event GrantLicenseForB(string license);
    event GrantLicenseForA(string license);
    event GrantAssignment(address indexed party);
    event AttemptAssignment(address indexed party);
    event MilestonePayment(bool milestone3Achieved, uint fund3);
    event GrantResearchLicense();
    event GrantCommercialLicense();
    event AuditRight();

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only party A can perform this action");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only party B can perform this action");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only either party A or B can perform this action");
        _;
    }

    // Constructor
    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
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
    }

    // On draft state
    function signAgreement() public {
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
        emit SignAgreement(msg.sender);
    }

    // On active state
    function contractRenewalCheck(bool renewDecision, uint _renewPeriod) public {
        require(block.timestamp < endDate && !isTerminated, "Contract renewal check can only be performed before end date and if not terminated");
        if (renewDecision) {
            isRenewed = true;
            endDate += _renewPeriod;
        } else {
            isTerminated = true;
            terminationDate = block.timestamp;
            emit ContractRenewalCheck(renewDecision);
        }
    }

    function evaluateBiocatalysts(string memory _biocatalyst) public onlyPartyA {
        require(keccak256(abi.encodePacked(_biocatalyst)) != keccak256(abi.encodePacked("E. coli")), "Biocatalyst must not be E. coli");
        violationDetails = "Attempted development of non-E. coli biocatalyst";
        violationDate = block.timestamp;
        isTerminated = true;
        emit EvaluateBiocatalysts(_biocatalyst);
    }

    function grantLicenseForB() public onlyPartyA {
        partyBLicense = "exclusive, worldwide, royalty-free";
        emit GrantLicenseForB(partyBLicense);
    }

    function grantLicenseForA() public onlyPartyB {
        partyALicense = "exclusive, royalty-free";
        emit GrantLicenseForA(partyALicense);
    }

    function grantAssignment() public onlyEitherParty {
        if (msg.sender == partyA) {
            partyBConsent = true;
        } else {
            partyAConsent = true;
        }
        emit GrantAssignment(msg.sender);
    }

    function attemptAssignment() public onlyEitherParty {
        require(!partyAConsent || !partyBConsent, "Assignment can only be attempted if consent is not given");
        violationDetails = "Attempted assignment without consent";
        violationDate = block.timestamp;
        isTerminated = true;
        emit AttemptAssignment(msg.sender);
    }

    function milestonePayment(bool _milestone3Achieved, uint _fund3) public onlyPartyB {
        require(_milestone3Achieved, "Milestone 3 must be achieved");
        milestone3Achieved = _milestone3Achieved;
        payable(partyA).transfer(_fund3);
        emit MilestonePayment(_milestone3Achieved, _fund3);
    }

    function grantResearchLicense() public onlyPartyA {
        require(!milestone3Achieved || isTerminated, "Research license can only be granted if milestone 3 is not achieved or contract is terminated");
        emit GrantResearchLicense();
    }

    function grantCommercialLicense() public onlyPartyB {
        emit GrantCommercialLicense();
    }

    function auditRight() public onlyPartyA {
        require(block.timestamp > nextAuditDate, "Audit right can only be exercised after next audit date");
        nextAuditDate += 365 days;
        auditStatus = "completed";
        emit AuditRight();
    }
}

pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    uint private executionDate;
    uint private effectiveDate;
    bool private isTerminated;
    uint private terminationDate;
    bool private insuranceStatus;
    bool private insuranceProofProvided;
    struct InsuranceLimits {
        uint singleIncident;
        uint annualAggregate;
        string rating;
    }
    InsuranceLimits private insuranceLimits;
    string private insuranceRating;
    uint private forecastedNeeds;
    string private supplySpecifications;
    uint private shelfLifePercentage;
    bool private auditAccess;
    uint private auditFrequency;
    uint private lastAuditDate;
    bool private auditNoticeProvided;
    string private auditDetails;
    bool private violationStatus;
    string private violationDetails;
    uint private violationDate;

    // Events
    event SignAgreement(address indexed party);
    event SupplyProducts(uint forecastedNeeds, string supplySpecifications);
    event EnsureShelfLife(uint shelfLifePercentage);
    event ApproveSpecificationDeviation(string deviationDetails);
    event MaintainInsurance(InsuranceLimits insuranceLimits);
    event ProvideInsuranceProof();
    event NotifyInsuranceChange(string changeDetails);
    event RequestAudit();
    event ConductAudit(string auditDetails);
    event TerminateContract();
    event BreachContract(string violationDetails);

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
        require(msg.sender == partyA || msg.sender == partyB, "Only either party can perform this action");
        _;
    }

    // Constructor
    constructor() {
        partyA = address("CUTANEA Life Sciences, Inc.");
        partyB = address("Ferrer Internacional, S.A.");
        effectiveDate = 1521565200; // 2018-03-01
        insuranceRating = "A";
        auditFrequency = 1; // 1 per year
    }

    // State transitions
    function signAgreement() public {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            lastAuditDate = effectiveDate;
        }
        emit SignAgreement(msg.sender);
    }

    function supplyProducts(uint _forecastedNeeds, string memory _supplySpecifications) public onlyPartyB {
        require(_forecastedNeeds != 0, "Forecasted needs cannot be null");
        forecastedNeeds = _forecastedNeeds;
        supplySpecifications = _supplySpecifications;
        emit SupplyProducts(_forecastedNeeds, _supplySpecifications);
    }

    function ensureShelfLife(uint _shelfLifePercentage) public onlyPartyB {
        require(_shelfLifePercentage >= 80, "Shelf life percentage must be at least 80%");
        shelfLifePercentage = _shelfLifePercentage;
        emit EnsureShelfLife(_shelfLifePercentage);
    }

    function approveSpecificationDeviation(string memory _deviationDetails) public onlyPartyA {
        require(bytes(_deviationDetails).length != 0, "Deviation details cannot be null");
        auditDetails = _deviationDetails;
        emit ApproveSpecificationDeviation(_deviationDetails);
    }

    function maintainInsurance(InsuranceLimits memory _insuranceLimits) public onlyEitherParty {
        require(_insuranceLimits.singleIncident >= 100000, "Single incident limit must be at least 100000");
        require(_insuranceLimits.annualAggregate >= 1000000, "Annual aggregate limit must be at least 1000000");
        require(keccak256(abi.encodePacked(_insuranceLimits.rating)) == keccak256(abi.encodePacked("A")), "Insurance rating must be A or better");
        insuranceStatus = true;
        insuranceLimits = _insuranceLimits;
        emit MaintainInsurance(_insuranceLimits);
    }

    function provideInsuranceProof() public onlyEitherParty {
        require(insuranceStatus, "Insurance status must be true");
        insuranceProofProvided = true;
        emit ProvideInsuranceProof();
    }

    function notifyInsuranceChange(string memory _changeDetails) public onlyEitherParty {
        require(insuranceStatus, "Insurance status must be true");
        emit NotifyInsuranceChange(_changeDetails);
    }

    function requestAudit() public onlyPartyA {
        require(!auditNoticeProvided, "Audit notice must not have been provided");
        require(block.timestamp - lastAuditDate >= 365 days, "At least 365 days must have passed since last audit");
        lastAuditDate = block.timestamp;
        auditNoticeProvided = true;
        emit RequestAudit();
    }

    function conductAudit(string memory _auditDetails) public onlyPartyA {
        require(auditNoticeProvided, "Audit notice must have been provided");
        auditAccess = true;
        auditDetails = _auditDetails;
        auditNoticeProvided = false;
        emit ConductAudit(_auditDetails);
    }

    function terminateContract() public onlyEitherParty {
        require(block.timestamp >= effectiveDate, "Contract must have started");
        require(!isTerminated, "Contract must not have been terminated");
        isTerminated = true;
        terminationDate = block.timestamp;
        emit TerminateContract();
    }

    function breachContract(string memory _violationDetails) public onlyEitherParty {
        require(bytes(_violationDetails).length != 0, "Violation details cannot be null");
        violationStatus = true;
        violationDetails = _violationDetails;
        violationDate = block.timestamp;
        emit BreachContract(_violationDetails);
    }
}

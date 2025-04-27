pragma solidity ^0.8.0;

contract ContractManagement {
    enum State { draft, active, terminated, violated }
    State public currentState;

    address public partyA;
    address public partyB;

    string public partyAName;
    string public partyBName;

    bool public partyASigned;
    bool public partyBSigned;

    uint public executionDate;
    uint public effectiveDate;
    uint public terminationDate;
    uint public lastAuditDate;
    uint public violationDate;

    bool public isTerminated;
    bool public insuranceStatus;
    bool public insuranceProofProvided;
    bool public auditAccess;
    bool public auditNoticeProvided;
    bool public violationStatus;

    struct InsuranceLimits {
        uint singleIncident;
        uint annualAggregate;
        string rating;
    }

    InsuranceLimits public insuranceLimits;

    string public supplySpecifications;
    uint public shelfLifePercentage;
    string public auditDetails;
    string public violationDetails;
    string public deviationDetails;
    string public changeDetails;
    string public insuranceDetails;

    event SignAgreement(address party);
    event SupplyProducts(string supplySpecifications, uint forecastedNeeds);
    event EnsureShelfLife(uint shelfLifePercentage);
    event ApproveSpecificationDeviation(string deviationDetails);
    event MaintainInsurance(InsuranceLimits insuranceLimits);
    event ProvideInsuranceProof();
    event NotifyInsuranceChange(string changeDetails);
    event RequestAudit();
    event ConductAudit(string auditDetails);
    event TerminateContract();
    event BreachContract(string violationDetails);
    event StateTransition(State from, State to);

    constructor() {
        partyAName = "CUTANEA Life Sciences, Inc.";
        partyBName = "Ferrer Internacional, S.A.";
        effectiveDate = 1522416000; // 2018-03-01
        currentState = State.draft;
    }

    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only party A can perform this action.");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only party B can perform this action.");
        _;
    }

    modifier eitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only either party can perform this action.");
        _;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            lastAuditDate = effectiveDate;
        }
        currentState = State.active;
        emit SignAgreement(msg.sender);
        emit StateTransition(State.draft, State.active);
    }

    function supplyProducts(uint forecastedNeeds, string memory supplySpecifications) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(forecastedNeeds != 0, "Forecasted needs cannot be zero.");
        supplySpecifications = supplySpecifications;
        forecastedNeeds = forecastedNeeds;
        emit SupplyProducts(supplySpecifications, forecastedNeeds);
    }

    function ensureShelfLife(uint shelfLifePercentage) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(shelfLifePercentage >= 80, "Shelf life percentage must be at least 80.");
        shelfLifePercentage = shelfLifePercentage;
        emit EnsureShelfLife(shelfLifePercentage);
    }

    function approveSpecificationDeviation(string memory deviationDetails) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(bytes(deviationDetails).length != 0, "Deviation details cannot be empty.");
        deviationDetails = deviationDetails;
        emit ApproveSpecificationDeviation(deviationDetails);
    }

    function maintainInsurance(InsuranceLimits memory insuranceLimits) public eitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(insuranceLimits.singleIncident >= 100000, "Single incident limit must be at least 100000.");
        require(insuranceLimits.annualAggregate >= 1000000, "Annual aggregate limit must be at least 1000000.");
        require(keccak256(bytes(insuranceLimits.rating)) == keccak256(bytes("A")) || keccak256(bytes(insuranceLimits.rating)) == keccak256(bytes("A+")), "Insurance rating must be A or better.");
        insuranceLimits = insuranceLimits;
        insuranceStatus = true;
        emit MaintainInsurance(insuranceLimits);
    }

    function provideInsuranceProof() public eitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(insuranceStatus, "Insurance status must be true.");
        insuranceProofProvided = true;
        emit ProvideInsuranceProof();
    }

    function notifyInsuranceChange(string memory changeDetails) public eitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(insuranceStatus, "Insurance status must be true.");
        changeDetails = changeDetails;
        emit NotifyInsuranceChange(changeDetails);
    }

    function requestAudit() public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(!auditNoticeProvided, "Audit notice already provided.");
        require(block.timestamp > lastAuditDate + 365 days, "Audit period not yet reached.");
        lastAuditDate = block.timestamp;
        auditNoticeProvided = true;
        emit RequestAudit();
    }

    function conductAudit(string memory auditDetails) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(auditNoticeProvided, "Audit notice not yet provided.");
        auditAccess = true;
        auditDetails = auditDetails;
        auditNoticeProvided = false;
        emit ConductAudit(auditDetails);
    }

    function terminateContract() public eitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > effectiveDate, "Contract period not yet reached.");
        require(!isTerminated, "Contract already terminated.");
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit TerminateContract();
        emit StateTransition(State.active, State.terminated);
    }

    function breachContract(string memory violationDetails) public eitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(bytes(violationDetails).length != 0, "Violation details cannot be empty.");
        violationStatus = true;
        violationDetails = violationDetails;
        violationDate = block.timestamp;
        currentState = State.violated;
        emit BreachContract(violationDetails);
        emit StateTransition(State.active, State.violated);
    }
}

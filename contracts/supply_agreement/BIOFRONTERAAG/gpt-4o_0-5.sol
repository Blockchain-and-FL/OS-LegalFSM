// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    struct InsuranceDetails {
        uint singleIncident;
        uint annualAggregate;
        string rating;
    }

    Party public partyA = Party("CUTANEA Life Sciences, Inc.", 0xAbC123..., false);
    Party public partyB = Party("Ferrer Internacional, S.A.", 0xDef456..., false);

    uint public executionDate;
    string public effectiveDate = "2018-03-01";
    bool public isTerminated = false;
    uint public terminationDate;
    bool public insuranceStatus = true;
    bool public insuranceProofProvided = false;
    InsuranceDetails public insuranceLimits;
    string public insuranceRating = "A";
    uint public forecastedNeeds;
    string public supplySpecifications;
    uint public shelfLifePercentage;
    bool public auditAccess = false;
    uint public auditFrequency = 1;
    uint public lastAuditDate;
    bool public auditNoticeProvided = false;
    string public auditDetails;
    bool public violationStatus = false;
    string public violationDetails;
    uint public violationDate;

    event StateTransition(State from, State to);
    event SignAgreement();
    event SupplyProducts();
    event EnsureShelfLife();
    event ApproveSpecificationDeviation();
    event MaintainInsurance();
    event ProvideInsuranceProof();
    event NotifyInsuranceChange();
    event RequestAudit();
    event ConductAudit();
    event TerminateContract();
    event BreachContract();

    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public onlyEitherParty {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            lastAuditDate = parseDate(effectiveDate);
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit SignAgreement();
    }

    function supplyProducts(uint _forecastedNeeds, string memory _supplySpecifications) public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(_forecastedNeeds != 0, "Forecasted needs not provided.");
        forecastedNeeds = _forecastedNeeds;
        supplySpecifications = _supplySpecifications;
        emit SupplyProducts();
    }

    function ensureShelfLife(uint _shelfLifePercentage) public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(_shelfLifePercentage >= 80, "Shelf life percentage too low.");
        shelfLifePercentage = _shelfLifePercentage;
        emit EnsureShelfLife();
    }

    function approveSpecificationDeviation(string memory _deviationDetails) public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        require(bytes(_deviationDetails).length != 0, "Deviation details not provided.");
        deviationDetails = _deviationDetails;
        emit ApproveSpecificationDeviation();
    }

    function maintainInsurance(InsuranceDetails memory _insuranceDetails) public onlyEitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(_insuranceDetails.singleIncident >= 100000, "Single incident limit too low.");
        require(_insuranceDetails.annualAggregate >= 1000000, "Annual aggregate limit too low.");
        require(keccak256(abi.encodePacked(_insuranceDetails.rating)) == keccak256(abi.encodePacked("A")), "Insurance rating not sufficient.");
        insuranceStatus = true;
        insuranceLimits = _insuranceDetails;
        emit MaintainInsurance();
    }

    function provideInsuranceProof() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(insuranceStatus, "Insurance status is not active.");
        insuranceProofProvided = true;
        emit ProvideInsuranceProof();
    }

    function notifyInsuranceChange(string memory _changeDetails) public onlyEitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(insuranceStatus, "Insurance status is not active.");
        insuranceDetails = _changeDetails;
        emit NotifyInsuranceChange();
    }

    function requestAudit() public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        require(!auditNoticeProvided, "Audit notice already provided.");
        require(block.timestamp >= lastAuditDate + 365 days, "Audit request too early.");
        lastAuditDate = block.timestamp;
        auditNoticeProvided = true;
        emit RequestAudit();
    }

    function conductAudit(string memory _auditDetails) public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        require(auditNoticeProvided, "Audit notice not provided.");
        auditAccess = true;
        auditDetails = _auditDetails;
        auditNoticeProvided = false;
        emit ConductAudit();
    }

    function terminateContract() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > parseDate(effectiveDate), "Effective date not reached.");
        require(!isTerminated, "Contract already terminated.");
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit TerminateContract();
        emit StateTransition(State.Active, State.Terminated);
    }

    function breachContract(string memory _violationDetails) public onlyEitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(bytes(_violationDetails).length != 0, "Violation details not provided.");
        violationStatus = true;
        violationDetails = _violationDetails;
        violationDate = block.timestamp;
        currentState = State.Violated;
        emit BreachContract();
        emit StateTransition(State.Active, State.Violated);
    }

    function parseDate(string memory date) internal pure returns (uint) {
        // Implement date parsing logic here
        return 0;
    }
}

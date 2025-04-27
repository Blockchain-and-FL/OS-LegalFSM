// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated, Violated }
    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }
    struct InsuranceDetails {
        uint singleIncident;
        uint annualAggregate;
        string rating;
    }

    Party public partyA;
    Party public partyB;
    State public currentState;
    uint public executionDate;
    string public effectiveDate = "2018-03-01";
    bool public isTerminated;
    uint public terminationDate;
    bool public insuranceStatus = true;
    bool public insuranceProofProvided;
    InsuranceDetails public insuranceLimits;
    string public insuranceRating = "A";
    uint public forecastedNeeds;
    string public supplySpecifications;
    uint public shelfLifePercentage;
    bool public auditAccess;
    uint public auditFrequency = 365 days;
    uint public lastAuditDate;
    bool public auditNoticeProvided;
    string public auditDetails;
    bool public violationStatus;
    string public violationDetails;
    uint public violationDate;

    // Events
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
    event StateTransition(State from, State to);

    constructor(address payable _partyA, address payable _partyB) {
        partyA = Party("CUTANEA Life Sciences, Inc.", _partyA, false);
        partyB = Party("Ferrer Internacional, S.A.", _partyB, false);
        currentState = State.Draft;
        isTerminated = false;
        insuranceProofProvided = false;
        auditAccess = false;
        auditNoticeProvided = false;
        violationStatus = false;
    }

    modifier onlyActor(address _actor) {
        require(msg.sender == _actor, "Unauthorized party.");
        _;
    }

    modifier inState(State _state) {
        require(currentState == _state, "Invalid state transition.");
        _;
    }

    function signAgreement() public inState(State.Draft) {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            lastAuditDate = parseDate(effectiveDate);
            emit SignAgreement();
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function supplyProducts(uint _forecastedNeeds, string memory _supplySpecifications) public inState(State.Active) onlyActor(partyB.wallet) {
        require(_forecastedNeeds > 0, "Forecasted needs required.");
        forecastedNeeds = _forecastedNeeds;
        supplySpecifications = _supplySpecifications;
        emit SupplyProducts();
    }

    function ensureShelfLife(uint _shelfLifePercentage) public inState(State.Active) onlyActor(partyB.wallet) {
        require(_shelfLifePercentage >= 80, "Shelf life percentage too low.");
        shelfLifePercentage = _shelfLifePercentage;
        emit EnsureShelfLife();
    }

    function approveSpecificationDeviation(string memory deviationDetails) public inState(State.Active) onlyActor(partyA.wallet) {
        require(bytes(deviationDetails).length > 0, "Deviation details required.");
        emit ApproveSpecificationDeviation();
        // Placeholder for storing deviation details
    }

    function maintainInsurance(InsuranceDetails memory _insuranceDetails) public inState(State.Active) {
        require(_insuranceDetails.singleIncident >= 100000, "Single incident limit insufficient.");
        require(_insuranceDetails.annualAggregate >= 1000000, "Annual aggregate limit insufficient.");
        require(keccak256(bytes(_insuranceDetails.rating)) >= keccak256(bytes(insuranceRating)), "Insurance rating too low.");

        insuranceStatus = true;
        insuranceLimits = _insuranceDetails;
        emit MaintainInsurance();
    }

    function provideInsuranceProof() public inState(State.Active) {
        require(insuranceStatus, "Insurance status not active.");
        insuranceProofProvided = true;
        emit ProvideInsuranceProof();
    }

    function notifyInsuranceChange(string memory changeDetails) public inState(State.Active) {
        require(insuranceStatus, "Insurance status not active.");
        // Placeholder for storing change details
        emit NotifyInsuranceChange();
    }

    function requestAudit() public inState(State.Active) onlyActor(partyA.wallet) {
        require(!auditNoticeProvided, "Audit notice already provided.");
        require(block.timestamp > lastAuditDate + auditFrequency, "Audit request is too soon.");

        lastAuditDate = block.timestamp;
        auditNoticeProvided = true;
        emit RequestAudit();
    }

    function conductAudit(string memory auditDetails_) public inState(State.Active) onlyActor(partyA.wallet) {
        require(auditNoticeProvided, "Audit notice not provided.");

        auditAccess = true;
        auditDetails = auditDetails_;
        auditNoticeProvided = false;
        emit ConductAudit();
    }

    function terminateContract() public inState(State.Active) {
        require(block.timestamp > parseDate(effectiveDate), "Contract not effective yet.");
        require(!isTerminated, "Contract already terminated.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit TerminateContract();
        emit StateTransition(State.Active, State.Terminated);
    }

    function breachContract(string memory _violationDetails) public inState(State.Active) {
        require(bytes(_violationDetails).length > 0, "Violation details required.");

        violationStatus = true;
        violationDetails = _violationDetails;
        violationDate = block.timestamp;
        currentState = State.Violated;
        emit BreachContract();
        emit StateTransition(State.Active, State.Violated);
    }

    function parseDate(string memory dateStr) private pure returns (uint) {
        // Simplified parsing assuming date format is fixed as YYYY-MM-DD
        bytes memory b = bytes(dateStr);
        return (uint(uint8(b[0])) * 10 + uint(uint8(b[1])) * 100 + uint(uint8(b[2])) * 1000 + uint(uint8(b[3])) * 10000 +
                uint(uint8(b[5])) * 10 + uint(uint8(b[6])) * 1000000 +
                uint(uint8(b[8])) * 10 + uint(uint8(b[9]))) * 86400; // Convert to Unix timestamp
    }
}
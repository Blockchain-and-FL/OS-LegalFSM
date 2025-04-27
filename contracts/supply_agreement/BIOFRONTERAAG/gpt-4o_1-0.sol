// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract SupplyContract {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA = Party("CUTANEA Life Sciences, Inc.", address(0), false);
    Party public partyB = Party("Ferrer Internacional, S.A.", address(0), false);

    uint256 public executionDate;
    uint256 public effectiveDate = 1520035200; // 2018-03-01
    bool public isTerminated = false;
    uint256 public terminationDate;

    bool public insuranceStatus = true;
    bool public insuranceProofProvided = false;

    struct InsuranceLimits {
        uint256 singleIncident;
        uint256 annualAggregate;
        string rating;
    }

    InsuranceLimits public insuranceLimits;
    string public insuranceRating = "A";

    uint256 public forecastedNeeds;
    string public supplySpecifications;
    uint256 public shelfLifePercentage;

    bool public auditAccess = false;
    uint256 public auditFrequency = 365 days;
    uint256 public lastAuditDate;
    bool public auditNoticeProvided = false;
    string public auditDetails;

    bool public violationStatus = false;
    string public violationDetails;
    uint256 public violationDate;

    // Events
    event SignAgreement();
    event StateTransition(State from, State to);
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
        require(msg.sender == partyA.wallet, "Unauthorized: Not Party A");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized: Not Party B");
        _;
    }

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        } else {
            revert("Unauthorized party.");
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            lastAuditDate = effectiveDate;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit SignAgreement();
    }

    function supplyProducts(uint256 _forecastedNeeds, string memory _supplySpecifications) public onlyPartyB {
        require(currentState == State.Active, "Invalid state.");
        require(_forecastedNeeds > 0, "Forecasted needs is required.");

        forecastedNeeds = _forecastedNeeds;
        supplySpecifications = _supplySpecifications;

        emit SupplyProducts();
    }

    function ensureShelfLife(uint256 _shelfLifePercentage) public onlyPartyB {
        require(currentState == State.Active, "Invalid state.");
        require(_shelfLifePercentage >= 80, "Shelf life percentage must be at least 80%.");

        shelfLifePercentage = _shelfLifePercentage;

        emit EnsureShelfLife();
    }

    function approveSpecificationDeviation(string memory deviationDetails) public onlyPartyA {
        require(currentState == State.Active, "Invalid state.");
        require(bytes(deviationDetails).length > 0, "Deviation details required.");

        emit ApproveSpecificationDeviation();
    }

    function maintainInsurance(
        uint256 _singleIncident,
        uint256 _annualAggregate,
        string memory _rating
    ) public {
        require(currentState == State.Active, "Invalid state.");
        require(
            _singleIncident >= 100000 && 
            _annualAggregate >= 1000000 && 
            keccak256(bytes(_rating)) == keccak256(bytes("A")),
            "Insurance requirements not met."
        );

        insuranceStatus = true;
        insuranceLimits = InsuranceLimits(_singleIncident, _annualAggregate, _rating);

        emit MaintainInsurance();
    }

    function provideInsuranceProof() public {
        require(currentState == State.Active, "Invalid state.");
        require(insuranceStatus, "Insurance is not maintained.");

        insuranceProofProvided = true;

        emit ProvideInsuranceProof();
    }

    function notifyInsuranceChange(string memory changeDetails) public {
        require(currentState == State.Active, "Invalid state.");
        require(insuranceStatus, "Insurance is not maintained.");

        emit NotifyInsuranceChange();
    }

    function requestAudit() public onlyPartyA {
        require(currentState == State.Active, "Invalid state.");
        require(!auditNoticeProvided, "Audit notice already provided.");
        require(block.timestamp >= lastAuditDate + auditFrequency, "Audit frequency not met.");

        lastAuditDate = block.timestamp;
        auditNoticeProvided = true;

        emit RequestAudit();
    }

    function conductAudit(string memory _auditDetails) public onlyPartyA {
        require(currentState == State.Active, "Invalid state.");
        require(auditNoticeProvided, "Audit notice not provided.");

        auditAccess = true;
        auditDetails = _auditDetails;
        auditNoticeProvided = false;

        emit ConductAudit();
    }

    function terminateContract() public {
        require(currentState == State.Active, "Invalid state.");
        require(block.timestamp > effectiveDate, "Cannot terminate before the effective date.");
        require(!isTerminated, "Contract already terminated.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;

        emit TerminateContract();
        emit StateTransition(State.Active, State.Terminated);
    }

    function breachContract(string memory _violationDetails) public {
        require(currentState == State.Active, "Invalid state.");
        require(bytes(_violationDetails).length > 0, "Violation details required.");

        violationStatus = true;
        violationDetails = _violationDetails;
        violationDate = block.timestamp;
        currentState = State.Violated;

        emit BreachContract();
        emit StateTransition(State.Active, State.Violated);
    }
}
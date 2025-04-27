// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    string public constant partyAName = "CUTANEA Life Sciences, Inc.";
    string public constant partyBName = "Ferrer Internacional, S.A.";

    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        bool signed;
    }
    
    struct InsuranceLimits {
        uint singleIncident;
        uint annualAggregate;
        string rating;
    }

    Party public partyA;
    Party public partyB;
    
    uint public executionDate;
    string public constant effectiveDate = "2018-03-01";
    bool public isTerminated;
    uint public terminationDate;

    bool public insuranceStatus = true;
    bool public insuranceProofProvided;
    InsuranceLimits public insuranceLimits;
    string public constant insuranceRating = "A";
    
    uint public forecastedNeeds;
    string public supplySpecifications;
    uint public shelfLifePercentage;
    
    bool public auditAccess;
    uint public auditFrequency = 1 years;
    uint public lastAuditDate;
    bool public auditNoticeProvided;
    string public auditDetails;
    
    bool public violationStatus;
    string public violationDetails;
    uint public violationDate;

    constructor() {
        currentState = State.Draft;
    }

    modifier onlyInState(State requiredState) {
        require(currentState == requiredState, "Invalid state for this action");
        _;
    }

    function signAgreement(address actor) external onlyInState(State.Draft) {
        require(
            keccak256(abi.encodePacked(partyAName)) == keccak256(abi.encodePacked(actor)) ||
            keccak256(abi.encodePacked(partyBName)) == keccak256(abi.encodePacked(actor)),
            "Actor must be either PartyA or PartyB"
        );

        if (keccak256(abi.encodePacked(actor)) == keccak256(abi.encodePacked(partyAName))) {
            partyA.signed = true;
        } else if (keccak256(abi.encodePacked(actor)) == keccak256(abi.encodePacked(partyBName))) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp; // Timestamp as execution date
            lastAuditDate = block.timestamp;
            currentState = State.Active;
        }
    }

    function supplyProducts(uint _forecastedNeeds, string memory _supplySpecifications) external onlyInState(State.Active) {
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyBName)), "Actor must be PartyB");
        require(_forecastedNeeds > 0, "Forecasted needs must not be null");

        forecastedNeeds = _forecastedNeeds;
        supplySpecifications = _supplySpecifications;
    }

    function ensureShelfLife(uint _shelfLifePercentage) external onlyInState(State.Active) {
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyBName)), "Actor must be PartyB");
        require(_shelfLifePercentage >= 80, "Shelf Life Percentage must be at least 80%");

        shelfLifePercentage = _shelfLifePercentage;
    }

    function approveSpecificationDeviation(string memory _deviationDetails) external onlyInState(State.Active) {
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyAName)), "Actor must be PartyA");
        require(bytes(_deviationDetails).length > 0, "Deviation details must not be null");

        auditDetails = _deviationDetails;
    }

    function maintainInsurance(InsuranceLimits memory _insuranceDetails) external onlyInState(State.Active) {
        require(_insuranceDetails.singleIncident >= 100000, "Single Incident limit too low");
        require(_insuranceDetails.annualAggregate >= 1000000, "Annual Aggregate limit too low");
        require(
            keccak256(abi.encodePacked(_insuranceDetails.rating)) >= keccak256(abi.encodePacked(insuranceRating)),
            "Insurance rating should be 'A' or better"
        );

        insuranceStatus = true;
        insuranceLimits = _insuranceDetails;
    }

    function provideInsuranceProof() external onlyInState(State.Active) {
        require(insuranceStatus, "Insurance status is not active");
        insuranceProofProvided = true;
    }

    function notifyInsuranceChange(string memory changeDetails) external onlyInState(State.Active) {
        require(insuranceStatus, "Insurance status is not active");
        require(bytes(changeDetails).length > 0, "Change details cannot be empty");
    }

    function requestAudit() external onlyInState(State.Active) {
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyAName)), "Actor must be PartyA");
        require(!auditNoticeProvided, "Audit notice already provided");
        require(block.timestamp >= lastAuditDate + auditFrequency, "Audit cannot be requested yet");

        lastAuditDate = block.timestamp;
        auditNoticeProvided = true;
    }

    function conductAudit(string memory _auditDetails) external onlyInState(State.Active) {
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyAName)), "Actor must be PartyA");
        require(auditNoticeProvided, "Audit notice not provided");

        auditAccess = true;
        auditDetails = _auditDetails;
        auditNoticeProvided = false;
    }

    function terminateContract() external onlyInState(State.Active) {
        require(block.timestamp > parseDate(effectiveDate), "Effective date must have passed");
        require(!isTerminated, "Contract already terminated");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
    }

    function breachContract(string memory _violationDetails) external onlyInState(State.Active) {
        require(bytes(_violationDetails).length > 0, "Violation details must not be empty");

        violationStatus = true;
        violationDetails = _violationDetails;
        violationDate = block.timestamp;
        currentState = State.Violated;
    }

    function parseDate(string memory dateString) internal pure returns (uint) {
        // Implement a function to parse the YYYY-MM-DD date format to Unix timestamp
        // This is a placeholder for where date parsing logic can be implemented
        return 0;
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractAgreement {

    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }
    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public effectiveDate;
    bool public isTerminated;
    uint256 public terminationDate;
    bool public insuranceStatus;
    bool public insuranceProofProvided;

    struct InsuranceLimits {
        uint256 singleIncident;
        uint256 annualAggregate;
        string rating;
    }
    InsuranceLimits public insuranceLimits;

    string public insuranceRating;
    string public forecastedNeeds;
    string public supplySpecifications;
    uint256 public shelfLifePercentage;
    bool public auditAccess;
    uint256 public auditFrequency; // Not used in the FSM logic
    uint256 public lastAuditDate;
    bool public auditNoticeProvided;
    string public auditDetails;
    bool public violationStatus;
    string public violationDetails;
    uint256 public violationDate;
    string public deviationDetails; //for approve_specification_deviation event
    string public changeDetails; //for notify_insurance_change event


    event StateTransition(State from, State to);
    event sign_agreement();
    event supply_products();
    event ensure_shelf_life();
    event approve_specification_deviation();
    event maintain_insurance();
    event provide_insurance_proof();
    event notify_insurance_change();
    event request_audit();
    event conduct_audit();
    event terminate_contract();
    event breach_contract();


    constructor(address partyAAddress, address partyBAddress) {
        partyA.name = "CUTANEA Life Sciences, Inc.";
        partyB.name = "Ferrer Internacional, S.A.";
        partyA.wallet = partyAAddress;
        partyB.wallet = partyBAddress;
        effectiveDate = 1519862400; // 2018-03-01
        insuranceRating = "A";
        auditFrequency = 1; // per year, not directly used in FSM
        currentState = State.draft;
    }



    function transferTo(address payable _to, uint256 _amount) internal {
        require(address(this).balance >= _amount, "Insufficient balance.");
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
}


    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            lastAuditDate = effectiveDate;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function supplyProducts(string memory _forecastedNeeds, string memory _supplySpecifications) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(bytes(_forecastedNeeds).length > 0, "Forecasted needs cannot be empty.");

        forecastedNeeds = _forecastedNeeds;
        supplySpecifications = _supplySpecifications;
        emit supply_products();
    }

    function ensureShelfLife(uint256 _shelfLifePercentage) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(_shelfLifePercentage >= 80, "Shelf life percentage is too low.");

        shelfLifePercentage = _shelfLifePercentage;
        emit ensure_shelf_life();
    }

    function approveSpecificationDeviation(string memory _deviationDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(bytes(_deviationDetails).length > 0, "Deviation details cannot be empty.");

        deviationDetails = _deviationDetails;
        emit approve_specification_deviation();
    }

    function maintainInsurance(uint256 _singleIncident, uint256 _annualAggregate, string memory _rating) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(_singleIncident >= 100000, "Single incident limit too low.");
        require(_annualAggregate >= 1000000, "Annual aggregate limit too low.");
        require(
            keccak256(bytes(_rating)) == keccak256(bytes("A")) || keccak256(bytes(_rating)) == keccak256(bytes("A+")),
            "Insurance rating too low."
        );

        insuranceLimits.singleIncident = _singleIncident;
        insuranceLimits.annualAggregate = _annualAggregate;
        insuranceLimits.rating = _rating;
        insuranceStatus = true;
        emit maintain_insurance();
    }

    function provideInsuranceProof() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(insuranceStatus, "Insurance must be active.");

        insuranceProofProvided = true;
        emit provide_insurance_proof();
    }

    function notifyInsuranceChange(string memory _changeDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
       require(insuranceStatus, "Insurance must be active.");

        changeDetails = _changeDetails;
        emit notify_insurance_change();
    }


    function requestAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!auditNoticeProvided, "Audit notice already provided.");
        require(block.timestamp >= lastAuditDate + 365 days, "Too early to request audit.");

        lastAuditDate = block.timestamp;
        auditNoticeProvided = true;
        emit request_audit();
    }

    function conductAudit(string memory _auditDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(auditNoticeProvided, "Audit notice not provided.");

        auditAccess = true;
        auditDetails = _auditDetails;
        auditNoticeProvided = false;
        emit conduct_audit();
    }

    function terminateContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > effectiveDate, "Contract cannot be terminated before effective date.");
        require(!isTerminated, "Contract already terminated.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_contract();
        emit StateTransition(State.active, State.terminated);

    }

    function breachContract(string memory _violationDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(bytes(_violationDetails).length > 0, "Violation details cannot be empty.");

        violationStatus = true;
        violationDetails = _violationDetails;
        violationDate = block.timestamp;
        currentState = State.violated;
        emit breach_contract();
        emit StateTransition(State.active, State.violated);
    }
}
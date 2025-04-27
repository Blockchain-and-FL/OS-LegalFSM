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
    uint256 public auditFrequency; // Not used in FSM logic, but declared for completeness
    uint256 public lastAuditDate;
    bool public auditNoticeProvided;
    string public auditDetails;

    bool public violationStatus;
    string public violationDetails;
    uint256 public violationDate;


    event StateTransition(State from, State to);
    event sign_agreement();
    event supply_products();
    event ensure_shelf_life();
    event approve_specification_deviation(string deviationDetails);
    event maintain_insurance();
    event provide_insurance_proof();
    event notify_insurance_change(string changeDetails);
    event request_audit();
    event conduct_audit();
    event terminate_contract();
    event breach_contract();
    event make_payment(); // Added for consistency with the example

    constructor(address _partyAWallet, address _partyBWallet) {
        partyA.name = "CUTANEA Life Sciences, Inc.";
        partyB.name = "Ferrer Internacional, S.A.";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        effectiveDate = 1519862400; // 2018-03-01
        insuranceRating = "A";
        auditFrequency = 1; // per year
        currentState = State.draft;
    }


    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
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
        require(_shelfLifePercentage >= 80, "Shelf life percentage too low.");

        shelfLifePercentage = _shelfLifePercentage;
        emit ensure_shelf_life();
    }

    function approveSpecificationDeviation(string memory deviationDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(bytes(deviationDetails).length > 0, "Deviation details cannot be empty.");

        emit approve_specification_deviation(deviationDetails);
    }


    function maintainInsurance(uint256 singleIncident, uint256 annualAggregate, string memory rating) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(singleIncident >= 100000, "Insufficient single incident limit.");
        require(annualAggregate >= 1000000, "Insufficient annual aggregate limit.");
        require(keccak256(bytes(rating)) == keccak256(bytes("A")) || keccak256(bytes(rating)) == keccak256(bytes("A+")), "Insurance rating too low.");

        insuranceLimits.singleIncident = singleIncident;
        insuranceLimits.annualAggregate = annualAggregate;
        insuranceLimits.rating = rating;

        insuranceStatus = true;
        emit maintain_insurance();
    }

    function provideInsuranceProof() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(insuranceStatus, "Insurance not active.");

        insuranceProofProvided = true;
        emit provide_insurance_proof();
    }

    function notifyInsuranceChange(string memory changeDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(insuranceStatus, "Insurance not active.");

        emit notify_insurance_change(changeDetails);
    }

    function requestAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!auditNoticeProvided, "Audit notice already provided.");
        require(block.timestamp >= lastAuditDate + 365 days, "Too soon for another audit.");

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



    // Helper function, assuming it's defined elsewhere
    function safeTransfer(address payable _to, uint256 _amount) internal {}


}
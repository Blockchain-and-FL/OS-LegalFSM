pragma solidity ^0.8.0;

enum State { draft, active, terminated, violated }

contract ContractAgreement {

    address public immutable partyA;
    address public immutable partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint256 public executionDate;
    uint256 public constant effectiveDate = 1519862400; // 2018-03-01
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
    uint256 public constant auditFrequency = 365 days; // 1 per year
    uint256 public lastAuditDate;
    bool public auditNoticeProvided;
    string public auditDetails;
    bool public violationStatus;
    string public violationDetails;
    uint256 public violationDate;


    State public currentState;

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


    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        partyAName = "CUTANEA Life Sciences, Inc.";
        partyBName = "Ferrer Internacional, S.A.";
        insuranceRating = "A";
        currentState = State.draft;
    }


    function safeTransfer(address payable _to, uint256 _amount) internal {
       (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }



    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");

        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }

        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            lastAuditDate = effectiveDate;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function supplyProducts(string memory _forecastedNeeds, string memory _supplySpecifications) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(bytes(_forecastedNeeds).length > 0, "Forecasted needs cannot be empty.");

        forecastedNeeds = _forecastedNeeds;
        supplySpecifications = _supplySpecifications;
        emit supply_products();
    }


    function ensureShelfLife(uint256 _shelfLifePercentage) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(_shelfLifePercentage >= 80, "Shelf life percentage must be 80% or greater.");

        shelfLifePercentage = _shelfLifePercentage;
        emit ensure_shelf_life();

    }

    function approveSpecificationDeviation(string memory deviationDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(bytes(deviationDetails).length > 0, "Deviation Details cannot be empty");


        emit approve_specification_deviation(deviationDetails);
    }

    function maintainInsurance(uint256 singleIncident, uint256 annualAggregate, string memory rating) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(singleIncident >= 100000, "Single incident limit too low.");
        require(annualAggregate >= 1000000, "Annual aggregate limit too low.");
        require(keccak256(bytes(rating)) == keccak256(bytes("A")) || keccak256(bytes(rating)) == keccak256(bytes("A+")), "Rating must be A or better.");  //Simplified comparison for "A" or better.

        insuranceStatus = true;
        insuranceLimits = InsuranceLimits(singleIncident, annualAggregate, rating);
        emit maintain_insurance();
    }


    function provideInsuranceProof() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(insuranceStatus, "Insurance must be active.");

        insuranceProofProvided = true;
        emit provide_insurance_proof();

    }


    function notifyInsuranceChange(string memory changeDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(insuranceStatus, "Insurance must be active.");
    
        emit notify_insurance_change(changeDetails);

    }

 function requestAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(!auditNoticeProvided, "Audit notice already provided.");
        require(block.timestamp >= lastAuditDate + 365 days, "Not enough time passed since last audit.");

        lastAuditDate = block.timestamp;
        auditNoticeProvided = true;
        emit request_audit();
    }


    function conductAudit(string memory _auditDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(auditNoticeProvided, "Audit notice not provided.");

        auditAccess = true;
        auditDetails = _auditDetails;
        auditNoticeProvided = false;
        emit conduct_audit();

    }

    function terminateContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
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
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(bytes(_violationDetails).length > 0, "Violation details cannot be empty.");

        violationStatus = true;
        violationDetails = _violationDetails;
        violationDate = block.timestamp;
        currentState = State.violated;
        emit breach_contract();
        emit StateTransition(State.active, State.violated);
    }
}
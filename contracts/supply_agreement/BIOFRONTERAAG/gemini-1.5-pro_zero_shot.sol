pragma solidity ^0.8.0;

contract ContractFSM {

    struct InsuranceLimits {
        uint singleIncident;
        uint annualAggregate;
        string rating;
    }

    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint public executionDate;
    uint public effectiveDate;
    bool public isTerminated;
    uint public terminationDate;
    bool public insuranceStatus;
    bool public insuranceProofProvided;
    InsuranceLimits public insuranceLimits;
    string public insuranceRating;
    string public forecastedNeeds;
    string public supplySpecifications;
    uint public shelfLifePercentage;
    bool public auditAccess;
    uint public auditFrequency; // Not used in FSM logic, but declared for completeness.
    uint public lastAuditDate;
    bool public auditNoticeProvided;
    string public auditDetails;
    bool public violationStatus;
    string public violationDetails;
    uint public violationDate;


    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    constructor() {
        partyAName = "CUTANEA Life Sciences, Inc.";
        partyBName = "Ferrer Internacional, S.A.";
        effectiveDate = 1519862400; // 2018-03-01
        insuranceRating = "A";
        auditFrequency = 1;//per year representation handled in guards.
        currentState = State.Draft;
    }

    modifier onlyPartyA() {
        require(msg.sender == address(this), "Only contract can call internally."); // Placeholder for real address resolution
        // In a real implementation, msg.sender should be compared against a stored address for partyA
        _;
    }
     modifier onlyPartyB() {
        require(msg.sender == address(this),"Only contract can call internally."); // Placeholder for real address resolution
        // In a real implementation, msg.sender should be compared against a stored address for partyB
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == address(this),"Only contract can call internally.");// Placeholder for real address resolution
       // In a real implementation, check if msg.sender is either partyA or partyB's address
        _;
    }


    event StateTransition(State from, State to);
    event AgreementSigned(address indexed party);
    event ProductsSupplied(string forecastedNeeds, string supplySpecifications);
    event ShelfLifeEnsured(uint shelfLifePercentage);
    event SpecificationDeviationApproved(string deviationDetails);
    event InsuranceMaintained(uint singleIncident, uint annualAggregate, string rating);
    event InsuranceProofProvided();
    event InsuranceChangeNotified(string changeDetails);
    event AuditRequested();
    event AuditConducted(string auditDetails);
    event ContractTerminated();
    event ContractBreached(string violationDetails);


    function signAgreement() public onlyEitherParty {
        require(currentState == State.Draft, "Invalid state");

        if (msg.sender == address(this)) { // Stand-in for partyA address check
           partyASigned = true;
           emit AgreementSigned(msg.sender);


        } else if (msg.sender == address(this)) { // Stand-in for partyB address check
            partyBSigned = true;
            emit AgreementSigned(msg.sender);

        }

        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            lastAuditDate = effectiveDate;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

    }




    function supplyProducts(string memory _forecastedNeeds, string memory _supplySpecifications) public onlyPartyB {
        require(currentState == State.Active, "Invalid state");
        require(bytes(_forecastedNeeds).length > 0, "Forecasted needs cannot be empty");

        forecastedNeeds = _forecastedNeeds;
        supplySpecifications = _supplySpecifications;
        emit ProductsSupplied(_forecastedNeeds, _supplySpecifications);

    }


    function ensureShelfLife(uint _shelfLifePercentage) public onlyPartyB {
        require(currentState == State.Active, "Invalid state");
        require(_shelfLifePercentage >= 80, "Shelf life percentage too low");
        shelfLifePercentage = _shelfLifePercentage;
        emit ShelfLifeEnsured(_shelfLifePercentage);

    }

        function approveSpecificationDeviation(string memory _deviationDetails) public onlyPartyA {
           require(currentState == State.Active,"Invalid state");
           require(bytes(_deviationDetails).length > 0, "Deviations Details cannot be null");

           emit SpecificationDeviationApproved(_deviationDetails);
        }



        function maintainInsurance(uint _singleIncident, uint _annualAggregate, string memory _rating) public onlyEitherParty{
             require(currentState == State.Active,"Invalid state");
             require(_singleIncident >= 100000,"Single Incident Limit not met");
             require(_annualAggregate >= 1000000,"Anual Aggregate limit not met");
             require(keccak256(bytes(_rating)) == keccak256(bytes("A")) || keccak256(bytes(_rating)) == keccak256(bytes("A+")), "Rating Should be A or better");

             insuranceStatus = true;
             insuranceLimits = InsuranceLimits(_singleIncident, _annualAggregate, _rating);

             emit InsuranceMaintained(_singleIncident,_annualAggregate,_rating);
        }

    function provideInsuranceProof() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state");
        require(insuranceStatus, "Insurance must be active");

        insuranceProofProvided = true;
        emit InsuranceProofProvided();
    }

    function notifyInsuranceChange(string memory _changeDetails) public onlyEitherParty {
        require(currentState == State.Active, "Invalid state");
        require(insuranceStatus, "Insurance must be active");

         emit InsuranceChangeNotified(_changeDetails);
    }


    function requestAudit() public onlyPartyA {
        require(currentState == State.Active, "Invalid state");
        require(!auditNoticeProvided, "Audit notice already provided");
        require(block.timestamp >= lastAuditDate + 365 days, "Too soon for another audit"); //Simplified representation of 365 days

        lastAuditDate = block.timestamp;
        auditNoticeProvided = true;
        emit AuditRequested();
    }

    function conductAudit(string memory _auditDetails) public onlyPartyA {
        require(currentState == State.Active, "Invalid state");
        require(auditNoticeProvided, "Audit notice not provided");


        auditAccess = true;
        auditDetails = _auditDetails;
        auditNoticeProvided = false;
        emit AuditConducted(_auditDetails);

    }

    function terminateContract() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state");
        require(block.timestamp > effectiveDate, "Contract cannot be terminated before effective date");
        require(!isTerminated, "Contract is already terminated");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
        emit ContractTerminated();
    }


    function breachContract(string memory _violationDetails) public onlyEitherParty {
        require(currentState == State.Active, "Invalid state");
        require(bytes(_violationDetails).length > 0, "Violation details cannot be empty");

        violationStatus = true;
        violationDetails = _violationDetails;
        violationDate = block.timestamp;
        currentState = State.Violated;
        emit StateTransition(State.Active, State.Violated);
       emit ContractBreached(_violationDetails);
    }



}
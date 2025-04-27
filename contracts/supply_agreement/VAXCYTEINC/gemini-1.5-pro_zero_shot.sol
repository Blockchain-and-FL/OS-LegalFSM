pragma solidity ^0.8.0;

contract ContractAgreement {

    struct Party {
        string name;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public contractEffectiveDate;
    uint256 public contractEndDate;
    uint256 public terminationNoticePeriod = 60 days; // Using seconds for days
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;

    bool public alternativeSupplierApproved;
    bool public priorityAllocation;
    uint256 public minimumCapacity = 10000;
    bool public productQualityStatus = true;
    string public auditStatus;


    bool[] public insuranceStatus;
    string public violationDetails;
    bool public isTerminated;


    uint256 public penaltyCompensation;
    uint256 public signDate;
     bool public isRenewed;
          uint public compensationAmount;




    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    event StateChanged(State newState);
    event AgreementSigned(uint256 signDate);
    event TerminationNoticed(uint256 terminationNoticeDate);
    event ContractRenewed(uint256 newEndDate);
    event PriorityAllocated(bool priorityAllocation);
    event AlternativeSupplierApproved(bool alternativeSupplierApproved);
    event AuditConducted(string auditStatus);
    event ProductQualityViolation(string violationDetails);
    event InsuranceStatusUpdated(bool[] newInsuranceStatus);
    event LateProductSupply(uint256 compensationAmount, string penaltyDetails);
    event CompensationPaid(uint256 amount);
    

    constructor() {
        partyA.name = "SutroVax";
        partyB.name = "Sutro";
        contractEffectiveDate = 1527584000; // 2018-05-29 in unix timestamp
        contractEndDate = 1625011200; // 2021-07-31 in unix timestamp
        insuranceStatus = [true, true];
        currentState = State.Draft;
         emit StateChanged(State.Draft);
       
    }

    modifier onlyParty(string memory _partyName) {
        require(
            keccak256(bytes(msg.sender)) == keccak256(bytes(partyA.name)) ||
                keccak256(bytes(msg.sender)) == keccak256(bytes(partyB.name)),
                "Only parties to the contract can call this function."
        );

        _;
    }


 function signAgreement() onlyParty(msg.sender)  {
        require(currentState == State.Draft, "Agreement is not in draft state.");

        if (keccak256(bytes(msg.sender)) == keccak256(bytes(partyA.name))) {
            partyA.signed = true;
        } else if (keccak256(bytes(msg.sender)) == keccak256(bytes(partyB.name))) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed && block.timestamp >= contractEffectiveDate && block.timestamp <= contractEndDate) {
            signDate = block.timestamp;
            currentState = State.Active;
            emit StateChanged(State.Active);
            emit AgreementSigned(signDate);
        }
    }


 function contractRenewalCheck(uint256 _renewPeriod) onlyParty(msg.sender) {
        require(currentState == State.Active, "Contract is not active.");
        require(block.timestamp > contractEndDate && !isTerminated, "Contract is not expired or already terminated.");

        isRenewed = true;
        contractEndDate = contractEndDate + _renewPeriod;
        emit ContractRenewed(contractEndDate);
    }


    function notifyTermination() onlyParty(msg.sender) {
        require(currentState == State.Active, "Contract is not active.");
        require(block.timestamp < contractEndDate - terminationNoticePeriod, "Termination notice period has passed.");

        terminationNoticeDate = block.timestamp;
        emit TerminationNoticed(terminationNoticeDate);
    }

    function earlyTermination()  onlyParty(partyA.name) {
        require(currentState == State.Active, "Contract is not active.");
        require(block.timestamp < contractEndDate && terminationNoticeDate > 0, "Conditions for early termination not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateChanged(State.Terminated);
    }


 function allocatePriorityCapacity(uint256 _capacity) onlyParty(partyB.name) {
        require(currentState == State.Active, "Contract is not active.");
        require(_capacity > minimumCapacity && !priorityAllocation, "Capacity is not sufficient or priority already allocated.");

        priorityAllocation = true;
        emit PriorityAllocated(priorityAllocation);
    }

    function approveAlternativeSupplier() onlyParty(partyB.name) {
        require(currentState == State.Active, "Contract is not active.");

        alternativeSupplierApproved = true;
         emit AlternativeSupplierApproved(alternativeSupplierApproved);
    }

    function conductAudit(string memory _auditStatus) onlyParty(partyA.name) {
        require(currentState == State.Active, "Contract is not active.");

        auditStatus = _auditStatus;
        emit AuditConducted(_auditStatus);
    }



 function productQualityViolation() onlyParty(msg.sender) {
        require(currentState == State.Active, "Contract is not active.");
        require(!productQualityStatus, "Product quality must be false for violation.");

        violationDetails = "Product quality does not meet agreement";
        currentState = State.Violated;
        emit StateChanged(State.Violated);
         emit ProductQualityViolation(violationDetails);

       
    }

    function updateInsuranceStatus(bool[] memory _newInsuranceStatus) onlyParty(msg.sender)  {
        require(currentState == State.Active, "Contract is not active.");

        insuranceStatus = _newInsuranceStatus;
       emit InsuranceStatusUpdated(_newInsuranceStatus);
    }


    function lateProductSupplyPartyA(uint256 _penaltyAmount, string memory _penaltyDetails, uint256 _agreedDeliveryDate) onlyParty(partyA.name) {
          require(currentState == State.Active, "Contract is not active.");
        require(block.timestamp > _agreedDeliveryDate, "Delivery is not late.");

        compensationAmount = _penaltyAmount;
         emit LateProductSupply(compensationAmount,_penaltyDetails);
         // Emit an event containing penalty details
    
    }

    function lateProductSupplyPartyB() onlyParty(partyB.name) {
                require(currentState == State.Active, "Contract is not active.");
        require(compensationAmount > 0, "No compensation due.");



        // In a real-world scenario, this would involve a transfer mechanism
        compensationAmount = 0;
               emit CompensationPaid(compensationAmount);
    }



}
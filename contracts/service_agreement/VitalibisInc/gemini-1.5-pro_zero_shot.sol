pragma solidity ^0.8.0;

contract Agreement {

    enum State { Draft, Active, Terminated }
    State public currentState;

    struct Party {
        string name;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public effectivePeriod = 365 days;
    uint256 public renewalPeriod = 365 days;
    uint256 public terminationNoticePeriod = 180 days;
    uint256 public nonSolicitationPeriod = 12 * 30 days;

    bool public nonSolicitationViolated;
    uint256 public adjustRateNoticeDate;
    uint256 public adjustFeeDate;
    uint256 public expectedRateChangeLimit = 10 * 1e16; // Representing 10% as a fixed-point number
    uint256 public rateChangeNoticePeriod = 30 days;
    bool public rateChangeApproval;
    bool public rateChangeDocumentation;
    bool public ownershipTransfer = true;
    string public patentOwnership;
    string public agreementJurisdiction = "California";
    uint256 public terminationDate;
    bool public isTerminated;
    bool public isRenewed;

    constructor() {
        partyA.name = "VITALIBIS INC";
        partyB.name = "VOTOCAST, Inc.";
        patentOwnership = partyB.name;
        currentState = State.Draft;
    }


    event AgreementSigned(address indexed party);
    event AgreementRenewed();
    event TerminationNotified(address indexed party);
    event AgreementTerminated();
    event RateAdjustmentNoticed(uint256 rateChangeLimit, bool rateChangeDocumentation);
    event FeeAdjusted();
    event ServiceInterruptionPenaltyPaid(uint256 penaltyFee);
    event NonSolicitationPenaltyPaid(uint256 penalty);
    event OwnershipTransferred();

    modifier onlyPartyA() {
        require(msg.sender == address(this), "Only Party A can call this function"); // Placeholder for real address check
        _;
    }

     modifier onlyPartyB() {
        require(msg.sender == address(this) , "Only Party B can call this function"); // Placeholder for real address check
        _;
    }


    function signAgreement() external {
        require(currentState == State.Draft, "Agreement not in draft state");

        if (msg.sender == address(this)) { // Placeholder for real address check partyA
            partyA.signed = true;
        } else if (msg.sender == address(this) ) { // Placeholder for real address check partyB
            partyB.signed = true;
        }

        emit AgreementSigned(msg.sender);


        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
        }
    }

    function contractRenewalCheck() external {
        require(currentState == State.Active, "Agreement not in active state");
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met");

        isRenewed = true;
        endDate = endDate + renewalPeriod;
        emit AgreementRenewed();
    }


    function notifyTermination() external {
        require(currentState == State.Active, "Agreement not in active state");
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late to notify termination");


        emit TerminationNotified(msg.sender);
    }



 function terminateAgreement() external {
        require(currentState == State.Active, "Agreement not in active state");
        require(block.timestamp < endDate , "Agreement already ended"); 

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;

        emit AgreementTerminated();
    }



 function adjustRateNotice(uint256 _rateChangeLimit, bool _rateChangeDocumentation) external onlyPartyB  {
        require(currentState == State.Active, "Agreement not in active state.");
        require(isRenewed, "Agreement not renewed.");


         if (_rateChangeLimit < expectedRateChangeLimit) {
            rateChangeApproval = true;
        } else if (_rateChangeLimit > expectedRateChangeLimit && _rateChangeDocumentation) {
            rateChangeApproval = true; 
        }

        if(rateChangeApproval){
            adjustRateNoticeDate = block.timestamp;
        }


        emit RateAdjustmentNoticed(_rateChangeLimit, _rateChangeDocumentation);
    }

    function adjustFee() external onlyPartyB{
        require(currentState == State.Active, "Agreement not in active state");
        require(block.timestamp > adjustRateNoticeDate + rateChangeNoticePeriod, "Too early to adjust fee");


        adjustFeeDate = block.timestamp;

        emit FeeAdjusted();
    }

    function checkServiceInterruption(uint256 _serviceInterruptHour, uint256 _currentMonthFee, uint256 _penaltyFee) external onlyPartyB {
        require(currentState == State.Active, "Agreement not in active state");
        require(_serviceInterruptHour > 3600 , "Service interruption too short");// 1 hour = 3600 seconds
        require(_penaltyFee < _currentMonthFee, "Penalty exceeds monthly fee");


        // Placeholder for Transfer to Party A
        emit ServiceInterruptionPenaltyPaid(_penaltyFee);
    }


    function enforceNonSolicitation(uint256 _salary, bool _nonSolicitationViolated) external  {
        require(currentState == State.Active, "Agreement not in active state");
        require((block.timestamp < (nonSolicitationPeriod + endDate)) ||  (block.timestamp < ( nonSolicitationPeriod + terminationDate)),"Non-solicitation period ended") ;
       require(_nonSolicitationViolated, "Non-solicitation not violated");

       
       uint256 penalty = 2 * _salary;
       // Placeholder for transfer to other party
      emit NonSolicitationPenaltyPaid(penalty);

    }


    function transferOwnership() external onlyPartyA{
        require(currentState == State.Active, "Agreement not in active state");
        require(ownershipTransfer, "Ownership transfer not allowed");


        patentOwnership = partyB.name;

        emit OwnershipTransferred();
    }


}
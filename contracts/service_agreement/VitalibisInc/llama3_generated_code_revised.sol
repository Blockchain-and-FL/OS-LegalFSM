pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated }
    State public currentState;

    address public partyA;
    address public partyB;

    string public partyAName;
    string public partyBName;

    bool public partyASigned;
    bool public partyBSigned;

    uint public executionDate;
    uint public endDate;
    uint public terminationNoticeDate;
    uint public terminationDate;

    bool public isTerminated;
    bool public isRenewed;

    uint public effectivePeriod;
    uint public renewalPeriod;
    uint public terminationNoticePeriod;
    uint public nonSolicitationPeriod;

    bool public nonSolicitationViolated;
    uint public expectedRateChangeLimit;
    uint public rateChangeNoticePeriod;
    bool public rateChangeApproval;
    bool public rateChangeDocumentation;

    bool public ownershipTransfer;
    string public patentOwnership;
    string public agreementJurisdiction;
    uint public adjustRateNoticeDate;

    event SignAgreement();
    event ContractRenewalCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event AdjustRateNotice();
    event AdjustFee();
    event CheckServiceInterruption();
    event EnforceNonSolicitation();
    event TransferOwnership();
    event StateTransition(State, State);

    modifier inState(State _state) {
        require(currentState == _state, "Invalid state");
        _;
    }

    modifier nonReentrant() {
        require(!isReentrant, "Reentrancy detected");
        isReentrant = true;
        _;
        isReentrant = false;
    }

    bool private isReentrant;

    constructor() {
        partyAName = "VITALIBIS INC";
        partyBName = "VOTOCAST, Inc.";
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        effectivePeriod = 365 days;
        renewalPeriod = 365 days;
        terminationNoticePeriod = 180 days;
        nonSolicitationPeriod = 12 * 30 days;
        nonSolicitationViolated = false;
        expectedRateChangeLimit = 10;
        rateChangeNoticePeriod = 30 days;
        rateChangeApproval = false;
        rateChangeDocumentation = false;
        ownershipTransfer = true;
        patentOwnership = partyBName;
        agreementJurisdiction = "California";
        isTerminated = false;
        isRenewed = false;
        currentState = State.draft;
    }

    function signAgreement() public inState(State.draft) nonReentrant {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit SignAgreement();
            emit StateTransition(State.draft, State.active);
        }
    }

    function contractRenewalCheck() public inState(State.active) nonReentrant {
        require(block.timestamp >= endDate && !isTerminated, "Invalid renewal check");
        isRenewed = true;
        endDate += renewalPeriod;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public inState(State.active) nonReentrant {
        require(block.timestamp <= endDate - terminationNoticePeriod && !isTerminated, "Invalid termination notice");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public inState(State.active) nonReentrant {
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Invalid termination");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit TerminateAgreement();
        emit StateTransition(State.active, State.terminated);
    }

    function adjustRateNotice(uint _rateChangeLimit, bool _rateChangeDocumentation) public inState(State.active) nonReentrant {
        require(msg.sender == partyB, "Unauthorized party");
        require(isRenewed, "Invalid rate change notice");
        if (_rateChangeLimit < expectedRateChangeLimit) {
            rateChangeApproval = true;
        } else if (_rateChangeLimit > expectedRateChangeLimit) {
            rateChangeApproval = _rateChangeDocumentation;
        }
        if (rateChangeApproval) {
            adjustRateNoticeDate = block.timestamp;
            emit AdjustRateNotice();
        }
    }

    function adjustFee() public inState(State.active) nonReentrant {
        require(msg.sender == partyB, "Unauthorized party");
        require(block.timestamp >= adjustRateNoticeDate + rateChangeNoticePeriod, "Invalid fee adjustment");
        uint adjustFeeDate = block.timestamp;
        emit AdjustFee();
    }

    function checkServiceInterruption(uint _serviceInterruptHour, uint _currentMonthFee, uint _penaltyFee) public inState(State.active) nonReentrant {
        require(msg.sender == partyB, "Unauthorized party");
        require(_serviceInterruptHour > 1 hours && _penaltyFee < _currentMonthFee, "Invalid service interruption");
        safeTransfer(payable(partyA), _penaltyFee);
        emit CheckServiceInterruption();
    }

    function enforceNonSolicitation(uint _salary, bool _nonSolicitationViolated) public inState(State.active) nonReentrant {
        require((block.timestamp <= endDate + nonSolicitationPeriod || block.timestamp <= terminationDate + nonSolicitationPeriod) && _nonSolicitationViolated, "Invalid non-solicitation enforcement");
        uint penalty = _salary * 2;
        safeTransfer(payable(msg.sender == partyA ? partyB : partyA), penalty);
        emit EnforceNonSolicitation();
    }

    function transferOwnership() public inState(State.active) nonReentrant {
        require(msg.sender == partyA, "Unauthorized party");
        require(ownershipTransfer, "Invalid ownership transfer");
        patentOwnership = partyBName;
        emit TransferOwnership();
    }

    function safeTransfer(address payable _recipient, uint _amount) internal {
        (bool success, ) = _recipient.call{ value: _amount }("");
        require(success, "Transfer failed");
    }
}

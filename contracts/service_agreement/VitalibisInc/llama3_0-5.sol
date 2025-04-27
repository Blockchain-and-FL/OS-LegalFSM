pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated }
    State public currentState;

    address public partyA;
    address public partyB;
    string public agreementJurisdiction;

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

    uint public adjustRateNoticeDate;
    uint public adjustFeeDate;
    uint public expectedRateChangeLimit;
    uint public rateChangeNoticePeriod;
    bool public rateChangeApproval;
    bool public rateChangeDocumentation;

    bool public ownershipTransfer;
    string public patentOwnership;

    constructor(string memory _partyAName, string memory _partyBName) {
        partyA = payable(address(uint160(uint256(keccak256(abi.encodePacked(_partyAName))))));
        partyB = payable(address(uint160(uint256(keccak256(abi.encodePacked(_partyBName))))));
        agreementJurisdiction = "California";
        currentState = State.draft;
        effectivePeriod = 1 * 365 days;
        renewalPeriod = 1 * 365 days;
        terminationNoticePeriod = 180 days;
        nonSolicitationPeriod = 12 * 30 days;
        expectedRateChangeLimit = 10;
        rateChangeNoticePeriod = 30 days;
        ownershipTransfer = true;
        patentOwnership = _partyBName;
    }

    event sign_agreement(address indexed actor);
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event adjust_rate_notice();
    event adjust_fee();
    event check_service_interruption();
    event enforce_non_solicitation();
    event transfer_ownership();
    event StateTransition(State from, State to);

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
            endDate = executionDate + effectivePeriod;
        }
        currentState = State.active;
        emit sign_agreement(msg.sender);
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated, "Invalid state transition.");
        isRenewed = true;
        endDate += renewalPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Invalid state transition.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Invalid state transition.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function adjustRateNotice(uint _rateChangeLimit, bool _rateChangeDocumentation) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(isRenewed, "Invalid state transition.");
        if (_rateChangeLimit < expectedRateChangeLimit) {
            rateChangeApproval = true;
        } else if (_rateChangeLimit > expectedRateChangeLimit) {
            rateChangeApproval = _rateChangeDocumentation;
        }
        if (rateChangeApproval) {
            adjustRateNoticeDate = block.timestamp;
        }
        emit adjust_rate_notice();
    }

    function adjustFee() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > adjustRateNoticeDate + rateChangeNoticePeriod, "Invalid state transition.");
        adjustFeeDate = block.timestamp;
        emit adjust_fee();
    }

    function checkServiceInterruption(uint _serviceInterruptHour, uint _currentMonthFee, uint _penaltyFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(_serviceInterruptHour > 1 hours && _penaltyFee < _currentMonthFee, "Invalid state transition.");
        safeTransfer(payable(partyA), _penaltyFee);
        emit check_service_interruption();
    }

    function enforceNonSolicitation(uint _salary, bool _nonSolicitationViolated) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require((block.timestamp < endDate + nonSolicitationPeriod) || (block.timestamp < terminationDate + nonSolicitationPeriod), "Invalid state transition.");
        require(_nonSolicitationViolated, "Invalid state transition.");
        uint penalty = _salary * 2;
        safeTransfer(payable(msg.sender == partyA ? partyB : partyA), penalty);
        emit enforce_non_solicitation();
    }

    function transferOwnership() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(ownershipTransfer, "Invalid state transition.");
        patentOwnership = partyB;
        emit transfer_ownership();
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

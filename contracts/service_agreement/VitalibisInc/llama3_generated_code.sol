pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated }
    State public currentState;

    address public partyA;
    address public partyB;
    string public partyAName;
    string public partyBName;
    uint public executionDate;
    uint public endDate;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    bool public isRenewed;
    bool public nonSolicitationViolated;
    uint public expectedRateChangeLimit;
    uint public rateChangeNoticePeriod;
    bool public rateChangeApproval;
    bool public rateChangeDocumentation;
    bool public ownershipTransfer;
    string public patentOwnership;
    string public agreementJurisdiction;

    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event adjust_rate_notice();
    event adjust_fee();
    event check_service_interruption();
    event enforce_non_solicitation();
    event transfer_ownership();
    event StateTransition(State, State);

    constructor() {
        partyAName = "VITALIBIS INC";
        partyBName = "VOTOCAST, Inc.";
        partyA = msg.sender;
        partyB = address(0); // set partyB address
        currentState = State.draft;
    }

    modifier inState(State state) {
        require(currentState == state, "Invalid state");
        _;
    }

    modifier nonReentrant() {
        require(!isRenewed, "Reentrancy detected");
        _;
    }

    function signAgreement() public inState(State.draft) nonReentrant {
        if (msg.sender == partyA) {
            partyA.signed = true;
        } else if (msg.sender == partyB) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + 1 years;
        }
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
        currentState = State.active;
    }

    function contractRenewalCheck() public inState(State.active) nonReentrant {
        require(block.timestamp >= endDate && !isTerminated, "Invalid renewal check");
        isRenewed = true;
        endDate += 1 years;
        emit contract_renewal_check();
    }

    function notifyTermination() public inState(State.active) nonReentrant {
        require(block.timestamp <= endDate - 180 days && !isTerminated, "Invalid termination notice");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public inState(State.active) nonReentrant {
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Invalid termination");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
        currentState = State.terminated;
    }

    function adjustRateNotice(uint rateChangeLimit, bool rateChangeDocumentation) public inState(State.active) nonReentrant {
        require(msg.sender == partyB, "Unauthorized party");
        require(isRenewed, "Invalid rate change notice");
        if (rateChangeLimit < expectedRateChangeLimit) {
            rateChangeApproval = true;
        } else if (rateChangeLimit > expectedRateChangeLimit) {
            rateChangeApproval = rateChangeDocumentation;
        }
        if (rateChangeApproval) {
            adjustRateNoticeDate = block.timestamp;
        }
        emit adjust_rate_notice();
    }

    function adjustFee() public inState(State.active) nonReentrant {
        require(block.timestamp >= adjustRateNoticeDate + 30 days, "Invalid fee adjustment");
        adjustFeeDate = block.timestamp;
        emit adjust_fee();
    }

    function checkServiceInterruption(uint serviceInterruptHour, uint currentMonthFee, uint penaltyFee) public inState(State.active) nonReentrant {
        require(msg.sender == partyB, "Unauthorized party");
        require(serviceInterruptHour > 1 hours && penaltyFee < currentMonthFee, "Invalid service interruption");
        safeTransfer(payable(partyA), penaltyFee);
        emit check_service_interruption();
    }

    function enforceNonSolicitation(uint salary, bool nonSolicitationViolated) public inState(State.active) nonReentrant {
        require((block.timestamp <= endDate + 12 months || block.timestamp <= terminationDate + 12 months) && nonSolicitationViolated, "Invalid non-solicitation enforcement");
        uint penalty = salary * 2;
        safeTransfer(payable(msg.sender == partyA ? partyB : partyA), penalty);
        emit enforce_non_solicitation();
    }

    function transferOwnership() public inState(State.active) nonReentrant {
        require(msg.sender == partyA && ownershipTransfer, "Unauthorized party or invalid ownership transfer");
        patentOwnership = partyBName;
        emit transfer_ownership();
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed");
    }
}

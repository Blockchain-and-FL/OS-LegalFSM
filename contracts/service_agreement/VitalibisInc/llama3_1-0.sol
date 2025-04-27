pragma solidity ^0.8.0;

contract Agreement {

    // State enum
    enum State { draft, active, terminated }

    // State variables
    State public currentState;
    address public partyAwallet;
    address public partyBwallet;
    string public partyAname;
    string public partyBname;
    bool public partyAsigned;
    bool public partyBsigned;
    uint public executionDate;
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
    uint public terminationDate;
    bool public isTerminated;
    bool public isRenewed;
    uint public terminationNoticeDate;
    uint public adjustRateNoticeDate;
    uint public adjustFeeDate;

    // Events
    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event adjust_rate_notice();
    event adjust_fee();
    event check_service_interruption();
    event enforce_non_solicitation();
    event transfer_ownership();
    event StateTransition(State previousState, State nextState);

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyAwallet, "Unauthorized party.");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyBwallet, "Unauthorized party.");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyAwallet || msg.sender == partyBwallet, "Unauthorized party.");
        _;
    }

    // Functions
    constructor() {
        partyAname = "VITALIBIS INC";
        partyBname = "VOTOCAST, Inc.";
        partyAsigned = false;
        partyBsigned = false;
        effectivePeriod = 365 days;
        renewalPeriod = 365 days;
        terminationNoticePeriod = 180 days;
        nonSolicitationPeriod = 12 * 30 days;
        expectedRateChangeLimit = 10;
        rateChangeNoticePeriod = 30 days;
        ownershipTransfer = true;
        patentOwnership = partyBname;
        agreementJurisdiction = "California";
        currentState = State.draft;
    }

    function signAgreement() public onlyEitherParty {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyAwallet) {
            partyAsigned = true;
        } else {
            partyBsigned = true;
        }
        if (partyAsigned && partyBsigned) {
            executionDate = block.timestamp;
            executionDate += effectivePeriod;
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= executionDate + effectivePeriod, "Renewal period not reached.");
        require(!isTerminated, "Contract is terminated.");
        isRenewed = true;
        executionDate += renewalPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= executionDate + terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= executionDate, "Contract has already terminated.");
        require(terminationNoticeDate != 0, "Termination notice not sent.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function adjustRateNotice(uint rateChangeLimit, bool rateChangeDocumentation) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(isRenewed, "Contract is not renewed.");
        if (rateChangeLimit < expectedRateChangeLimit) {
            rateChangeApproval = true;
        } else if (rateChangeLimit > expectedRateChangeLimit) {
            rateChangeApproval = rateChangeDocumentation;
        }
        if (rateChangeApproval) {
            adjustRateNoticeDate = block.timestamp;
            emit adjust_rate_notice();
        }
    }

    function adjustFee() public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= adjustRateNoticeDate + rateChangeNoticePeriod, "Rate change notice period not reached.");
        adjustFeeDate = block.timestamp;
        emit adjust_fee();
    }

    function checkService Interruption(uint serviceInterruptHour, uint currentMonthFee, uint penaltyFee) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(serviceInterruptHour > 1 hours, "Service interruption hour not met.");
        require(penaltyFee < currentMonthFee, "Penalty fee too high.");
        safeTransfer(partyAwallet, penaltyFee);
        emit check_service_interruption();
    }

    function enforceNonSolicitation(uint salary, bool nonSolicitationViolated) public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require((block.timestamp <= executionDate + nonSolicitationPeriod) || (block.timestamp <= terminationDate + nonSolicitationPeriod), "Non-solicitation period not reached.");
        require(nonSolicitationViolated, "Non-solicitation violation not detected.");
        uint penalty = salary * 2;
        safeTransfer(partyAwallet == msg.sender ? partyBwallet : partyAwallet, penalty);
        emit enforce_non_solicitation();
    }

    function transferOwnership() public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(ownershipTransfer, "Ownership transfer not allowed.");
        patentOwnership = partyBname;
        emit transfer_ownership();
    }
}

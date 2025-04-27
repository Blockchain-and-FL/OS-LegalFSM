pragma solidity ^0.8.0;

enum State { draft, active, terminated }

contract Agreement {

    address payable public partyA;
    address payable public partyB;

    string public partyAName;
    string public partyBName;

    bool public partyASigned;
    bool public partyBSigned;

    uint256 public executionDate;
    uint256 public endDate;

    uint256 public effectivePeriod;
    uint256 public renewalPeriod;
    uint256 public terminationNoticePeriod;

    uint256 public nonSolicitationPeriod;
    bool public nonSolicitationViolated;

    uint256 public expectedRateChangeLimit; // Percentage value (e.g., 10 for 10%)
    uint256 public rateChangeNoticePeriod;
    bool public rateChangeApproval;
    bool public rateChangeDocumentation;

    bool public ownershipTransfer;
    string public patentOwnership;


    string public agreementJurisdiction;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public isRenewed;


    uint256 public terminationNoticeDate;
    uint256 public adjustRateNoticeDate;
    uint256 public adjustFeeDate;
    

    State public currentState;

    event StateTransition(State from, State to);
    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event adjust_rate_notice();
    event adjust_fee();
    event check_service_interruption();
    event enforce_non_solicitation();
    event transfer_ownership();
    event make_payment();



    constructor(address payable _partyA, address payable _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        partyAName = "VITALIBIS INC";
        partyBName = "VOTOCAST, Inc.";
        effectivePeriod = 1 * 365 days;
        renewalPeriod = 1 * 365 days;
        terminationNoticePeriod = 180 days;
        nonSolicitationPeriod = 12 * 30 days;
        expectedRateChangeLimit = 10; // 10%
        rateChangeNoticePeriod = 30 days;
        ownershipTransfer = true;
        patentOwnership = partyBName;
        agreementJurisdiction = "California";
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
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);

        }
        emit sign_agreement();
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met.");

        isRenewed = true;
        endDate = endDate + renewalPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late for termination notice.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate, "Agreement already expired.");
         require(terminationNoticeDate != 0, "Termination notice not given.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function adjustRateNotice(uint256 rateChangeLimit, bool rateChangeDoc) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(isRenewed, "Agreement not renewed.");

        if (rateChangeLimit < expectedRateChangeLimit) {
            rateChangeApproval = true;
        } else if (rateChangeLimit > expectedRateChangeLimit && rateChangeDoc ) {
            rateChangeApproval = true;
        }

         if (rateChangeApproval) {
            adjustRateNoticeDate = block.timestamp;
        }

        rateChangeDocumentation = rateChangeDoc; // Store provided doc status
        emit adjust_rate_notice();
    }

    function adjustFee() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > adjustRateNoticeDate + rateChangeNoticePeriod, "Too early for fee adjustment.");

        adjustFeeDate = block.timestamp;
        emit adjust_fee();
    }

    function checkServiceInterruption(uint256 serviceInterruptHour, uint256 currentMonthFee, uint256 penaltyFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(serviceInterruptHour > 1 hours && penaltyFee < currentMonthFee, "Conditions for penalty not met.");

        safeTransfer(partyA, penaltyFee);
        emit check_service_interruption();
    }


    function enforceNonSolicitation(uint256 salary, bool nonSolViolated) public {
        require(currentState == State.active, "Invalid state transition.");
         require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require((block.timestamp < endDate + nonSolicitationPeriod) || (block.timestamp < terminationDate + nonSolicitationPeriod && terminationDate != 0), "Non-solicitation period passed.");
        require(nonSolViolated, "Non-solicitation not violated.");

        nonSolicitationViolated = nonSolViolated;
        uint256 penalty = salary * 2;
        if (msg.sender == partyA) {
           safeTransfer(partyB, penalty);
        } else {
            safeTransfer(partyA, penalty);
        }
        emit enforce_non_solicitation();

    }



    function transferOwnership() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(ownershipTransfer, "Ownership transfer not allowed.");

        patentOwnership = partyBName;
        emit transfer_ownership();

    }
}
pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }
    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public effectivePeriod;
    uint256 public renewalPeriod;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public isRenewed;

    uint256 public nonSolicitationPeriod;
    bool public nonSolicitationViolated;

    uint256 public expectedRateChangeLimit;
    uint256 public rateChangeNoticePeriod;
    bool public rateChangeApproval;
    bool public rateChangeDocumentation;
    uint256 public adjustRateNoticeDate;
    uint256 public adjustFeeDate;


    bool public ownershipTransfer;
    string public patentOwnership;
    string public agreementJurisdiction;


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



    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA.name = "VITALIBIS INC";
        partyB.name = "VOTOCAST, Inc.";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        
        effectivePeriod = 1 * 365 days;
        renewalPeriod = 1 * 365 days;
        terminationNoticePeriod = 180 days;
        nonSolicitationPeriod = 12 * 30 days;
        expectedRateChangeLimit = 10 * 10**16; // 10% represented as 0.1 * 10**18
        rateChangeNoticePeriod = 30 days;
        ownershipTransfer = true;
        patentOwnership = partyB.name;
        agreementJurisdiction = "California";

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
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late for termination notice.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Termination conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function adjustRateNotice(uint256 rateChangeLimit, bool rateChangeDoc) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(isRenewed, "Contract not renewed.");

        if (rateChangeLimit < expectedRateChangeLimit) {
            rateChangeApproval = true;
        } else if (rateChangeDoc) {
            rateChangeApproval = true;
        }

        if (rateChangeApproval) {
            adjustRateNoticeDate = block.timestamp;
        }
        rateChangeDocumentation = rateChangeDoc; // Store the documentation status
        emit adjust_rate_notice();
    }

    function adjustFee() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > adjustRateNoticeDate + rateChangeNoticePeriod, "Too early to adjust fee.");

        adjustFeeDate = block.timestamp;
        emit adjust_fee();
    }

    function checkServiceInterruption(uint256 serviceInterruptHour, uint256 currentMonthFee, uint256 penaltyFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(serviceInterruptHour > 1 hours && penaltyFee < currentMonthFee, "Conditions for penalty not met.");

        safeTransfer(partyA.wallet, penaltyFee);
        emit check_service_interruption();
    }


    function enforceNonSolicitation(uint256 salary, bool nonSolicitationViolatedInput) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require((block.timestamp < endDate + nonSolicitationPeriod) || (terminationDate != 0 && block.timestamp < terminationDate + nonSolicitationPeriod ), "Non-solicitation period passed.");
        require(nonSolicitationViolatedInput, "Non-solicitation not violated.");

        uint256 penalty = 2 * salary;
        nonSolicitationViolated = true;
        safeTransfer(msg.sender == partyA.wallet ? partyB.wallet : partyA.wallet, penalty);
        emit enforce_non_solicitation();

    }


    function transferOwnership() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(ownershipTransfer, "Ownership transfer not allowed.");

        patentOwnership = partyB.name;
        emit transfer_ownership();
    }


    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}
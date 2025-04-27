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
    uint256 public nonSolicitationPeriod;
    bool public nonSolicitationViolated;
    uint256 public adjustRateNoticeDate;
    uint256 public adjustFeeDate;
    uint256 public expectedRateChangeLimit;
    uint256 public rateChangeNoticePeriod;
    bool public rateChangeApproval;
    bool public rateChangeDocumentation;
    bool public ownershipTransfer;
    string public patentOwnership;
    string public agreementJurisdiction;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public isRenewed;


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
    event make_payment(address indexed from, address indexed to, uint indexed amount);



    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA.name = "VITALIBIS INC";
        partyB.name = "VOTOCAST, Inc.";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        effectivePeriod = 365 days;
        renewalPeriod = 365 days;
        terminationNoticePeriod = 180 days;
        nonSolicitationPeriod = 360 days; 
        expectedRateChangeLimit = 10 * 10**16; // 10% represented as 0.1 * 10**18
        rateChangeNoticePeriod = 30 days;
        ownershipTransfer = true;
        patentOwnership = partyB.name;
        agreementJurisdiction = "California";
        currentState = State.draft;
    }



    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        } else {
            revert("Unauthorized party.");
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
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late for termination notice.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate, "Agreement already expired.");
        require(terminationNoticeDate != 0, "Termination notice not issued.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function adjustRateNotice(uint256 rateChangeLimit, bool documentation) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(isRenewed, "Agreement not renewed.");

        if (rateChangeLimit < expectedRateChangeLimit) {
            rateChangeApproval = true;
        } else {
            rateChangeApproval = documentation; // Approve only if documentation is provided
            rateChangeDocumentation = documentation; //Store whether documentation provided
        }

        if (rateChangeApproval) {
            adjustRateNoticeDate = block.timestamp;
        }
        emit adjust_rate_notice();
    }


    function adjustFee() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > adjustRateNoticeDate + rateChangeNoticePeriod, "Rate change notice period not passed.");
        adjustFeeDate = block.timestamp;
        emit adjust_fee();
    }

    function checkServiceInterruption(uint256 serviceInterruptHour, uint256 currentMonthFee, uint256 penaltyFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(serviceInterruptHour > 1 hours && penaltyFee < currentMonthFee, "Service interruption conditions not met.");


        safeTransfer(payable(partyA.wallet), penaltyFee);
         emit check_service_interruption();

        emit make_payment(partyB.wallet, partyA.wallet, penaltyFee); 

    }

    function enforceNonSolicitation(uint256 salary, bool violated) public {
        require(currentState == State.active, "Invalid state transition.");
        require((block.timestamp < nonSolicitationPeriod + endDate) || (block.timestamp < nonSolicitationPeriod + terminationDate ), "Non-solicitation period passed.");
        require(violated, "Non-solicitation not violated.");
        nonSolicitationViolated = true; 
        uint256 penalty = 2 * salary;  // Double penalty as specified

        if (msg.sender == partyA.wallet) {
        safeTransfer(payable(partyB.wallet), penalty);
        }
       else if (msg.sender == partyB.wallet) {
        safeTransfer(payable(partyA.wallet), penalty);
        }
        emit enforce_non_solicitation();
         emit make_payment(msg.sender, (msg.sender == partyA.wallet)? partyB.wallet : partyA.wallet, penalty);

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
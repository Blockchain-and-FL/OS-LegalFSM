// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA = Party("VITALIBIS INC", payable(0xAddressA), false);
    Party public partyB = Party("VOTOCAST, Inc.", payable(0xAddressB), false);

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public adjustRateNoticeDate;
    uint256 public adjustFeeDate;

    uint256 constant effectivePeriod = 365 days;
    uint256 constant renewalPeriod = 365 days;
    uint256 constant terminationNoticePeriod = 180 days;
    uint256 constant nonSolicitationPeriod = 360 days;
    uint256 constant rateChangeNoticePeriod = 30 days;
    uint256 constant expectedRateChangeLimit = 10;

    bool public isTerminated = false;
    bool public isRenewed = false;
    bool public rateChangeApproval = false;
    bool public ownershipTransfer = true;
    bool public nonSolicitationViolated = false;

    string public patentOwnership = partyB.name;
    string public agreementJurisdiction = "California";

    event StateTransition(State from, State to);
    event SignAgreement();
    event ContractRenewalCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event AdjustRateNotice();
    event AdjustFee();
    event CheckServiceInterruption();
    event EnforceNonSolicitation();
    event TransferOwnership();

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit SignAgreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met.");
        isRenewed = true;
        endDate += renewalPeriod;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Termination conditions not met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function adjustRateNotice(uint256 rateChangeLimit, bool rateChangeDocumentation) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(isRenewed, "Rate change not allowed unless renewed.");

        if (rateChangeLimit < expectedRateChangeLimit) {
            rateChangeApproval = true;
        } else if (rateChangeLimit > expectedRateChangeLimit) {
            rateChangeApproval = rateChangeDocumentation;
        }

        if (rateChangeApproval) {
            adjustRateNoticeDate = block.timestamp;
            emit AdjustRateNotice();
        }
    }

    function adjustFee() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp >= adjustRateNoticeDate + rateChangeNoticePeriod, "Fee adjustment period not met.");
        adjustFeeDate = block.timestamp;
        emit AdjustFee();
    }

    function checkServiceInterruption(uint256 serviceInterruptHour, uint256 currentMonthFee, uint256 penaltyFee) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(serviceInterruptHour > 1 hours && penaltyFee < currentMonthFee, "Service interruption conditions not met.");
        safeTransfer(partyA.wallet, penaltyFee);
        emit CheckServiceInterruption();
    }

    function enforceNonSolicitation(uint256 salary, bool nonSolicitationViolated) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(nonSolicitationViolated, "Non-solicitation not violated.");
        require(block.timestamp <= (nonSolicitationPeriod + endDate) || block.timestamp <= (nonSolicitationPeriod + terminationDate), "Non-solicitation period passed.");

        uint256 penalty = salary * 2;
        if (msg.sender == partyA.wallet) {
            safeTransfer(partyB.wallet, penalty);
        } else {
            safeTransfer(partyA.wallet, penalty);
        }
        emit EnforceNonSolicitation();
    }

    function transferOwnership() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(ownershipTransfer, "Ownership transfer not allowed.");
        patentOwnership = partyB.name;
        emit TransferOwnership();
    }

    function safeTransfer(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Insufficient balance.");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }

    receive() external payable {}
}
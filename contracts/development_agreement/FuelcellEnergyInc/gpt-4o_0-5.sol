// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Expired, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    uint256 public executionDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public notifyTerminationOfChangeDate;
    uint256 public changeControlDate;
    uint256 public notifyChangeControlDate;
    bool public generation1UsageCheck;
    bool public generation2UsageCheck;
    bool public writtenApproval;
    bool public changeControl;
    string public patentOwnership;

    uint256 constant effectivePeriod = 2 * 365 days;
    uint256 constant terminationNoticePeriod = 60 days;
    uint256 constant changeInControlPeriod = 15 days;

    event SignAgreement();
    event CheckAgreementExpiration();
    event AcquireWrittenApproval();
    event CheckUsageRights();
    event HappenChangeOfControl();
    event NotifyChangeOfControl();
    event NotifyTerminationOnChangeControl();
    event TerminateOnChangeOfControl();
    event TerminateNotification();
    event TerminateAgreement();
    event StateTransition(State from, State to);

    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party("EonMobil", _partyAWallet, false);
        partyB = Party("FuelCell Energy(FCE)", _partyBWallet, false);
        patentOwnership = partyA.name;
        currentState = State.Draft;
    }

    function signAgreement() public {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        } else {
            revert("Unauthorized party.");
        }
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit SignAgreement();
    }

    function checkAgreementExpiration() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > executionDate + effectivePeriod, "Agreement is still active.");
        patentOwnership = partyA.name;
        terminationDate = block.timestamp;
        currentState = State.Expired;
        emit CheckAgreementExpiration();
        emit StateTransition(State.Active, State.Expired);
    }

    function acquireWrittenApproval(bool _writtenApproval) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        writtenApproval = _writtenApproval;
        emit AcquireWrittenApproval();
    }

    function checkUsageRights(bool _generation1UsageCheck, bool _generation2UsageCheck) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(!_generation1UsageCheck || !_generation2UsageCheck || !writtenApproval, "Usage rights are valid.");
        terminationDate = block.timestamp;
        currentState = State.Violated;
        emit CheckUsageRights();
        emit StateTransition(State.Active, State.Violated);
    }

    function happenChangeOfControl() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        changeControl = true;
        changeControlDate = block.timestamp;
        emit HappenChangeOfControl();
    }

    function notifyChangeOfControl() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= changeControlDate + 1 days, "Notification period has passed.");
        notifyChangeControlDate = block.timestamp;
        emit NotifyChangeOfControl();
    }

    function notifyTerminationOnChangeControl() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(changeControl, "No change of control detected.");
        notifyTerminationOfChangeDate = block.timestamp;
        emit NotifyTerminationOnChangeControl();
    }

    function terminateOnChangeOfControl() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > notifyTerminationOfChangeDate + changeInControlPeriod, "Termination period has not passed.");
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit TerminateOnChangeOfControl();
        emit StateTransition(State.Active, State.Terminated);
    }

    function terminateNotification() public {
        require(currentState == State.Active, "Invalid state transition.");
        if (msg.sender != partyA.wallet && msg.sender != partyB.wallet) {
            revert("Unauthorized party.");
        }
        terminationNoticeDate = block.timestamp;
        emit TerminateNotification();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination notice period has not passed.");
        patentOwnership = partyA.name;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }
}
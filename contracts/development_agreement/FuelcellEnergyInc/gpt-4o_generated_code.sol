// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {
    enum State { Draft, Active, Expired, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint public executionDate;
    uint public effectivePeriod = 2 * 365 days;
    uint public terminationNoticePeriod = 60 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    string public generation1Usage = "Carbon Capture";
    string[] public generation2Usage = ["Power Applications", "Hydrogen Applications"];
  
    bool public generation1UsageCheck;
    bool public generation2UsageCheck;
    bool public writtenApproval;
    string public patentOwnership;
    uint public changeInControlPeriod = 15 days;
    bool public changeControl;

    uint public changeControlDate;
    uint public notifyChangeControlDate;
    uint public notifyTerminationOfChangeDate;

    event SignAgreement();
    event StateTransition(State from, State to);
    event AgreementExpired();
    event WrittenApprovalAcquired();
    event UsageRightsChecked();
    event ChangeOfControlHappened();
    event ChangeOfControlNotified();
    event TerminationOnChangeOfControlNotified();
    event TerminationNotification();
    event AgreementTerminated();
    event AgreementViolated();

    constructor() {
        partyA = Party("EonMobil", msg.sender, false);
        partyB = Party("FuelCell Energy(FCE)", msg.sender, false);
        currentState = State.Draft;
        patentOwnership = partyA.name;
    }

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Not a party member.");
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
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        
        emit SignAgreement();
    }

    function checkAgreementExpiration() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > executionDate + effectivePeriod, "Agreement still active.");
        
        patentOwnership = partyA.name;
        terminationDate = block.timestamp;
        currentState = State.Expired;
        emit AgreementExpired();
        emit StateTransition(State.Active, State.Expired);
    }

    function acquireWrittenApproval(bool _writtenApproval) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        
        writtenApproval = _writtenApproval;
        emit WrittenApprovalAcquired();
    }

    function checkUsageRights(bool _generation1UsageCheck, bool _generation2UsageCheck) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        generation1UsageCheck = _generation1UsageCheck;
        generation2UsageCheck = _generation2UsageCheck;
        
        require(
            (!generation1UsageCheck || !generation2UsageCheck) || !writtenApproval,
            "Usage rights are valid."
        );

        terminationDate = block.timestamp;
        currentState = State.Violated;
        emit UsageRightsChecked();
        emit StateTransition(State.Active, State.Violated);
    }

    function happenChangeOfControl() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        changeControl = true;
        changeControlDate = block.timestamp;
        emit ChangeOfControlHappened();
    }

    function notifyChangeOfControl() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= changeControlDate + 1 days, "Notification period expired.");
        
        notifyChangeControlDate = block.timestamp;
        emit ChangeOfControlNotified();
    }

    function notifyTerminationOnChangeControl() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(changeControl, "Change control not happened.");
        
        notifyTerminationOfChangeDate = block.timestamp;
        emit TerminationOnChangeOfControlNotified();
    }

    function terminateOnChangeOfControl() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > notifyTerminationOfChangeDate + changeInControlPeriod, "Termination period not reached.");
        
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit AgreementTerminated();
        emit StateTransition(State.Active, State.Terminated);
    }

    function terminateNotification() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        terminationNoticeDate = block.timestamp;
        emit TerminationNotification();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination period not reached.");
        
        patentOwnership = partyA.name;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit AgreementTerminated();
        emit StateTransition(State.Active, State.Terminated);
    }
}
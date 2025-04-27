// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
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
    uint256 public notifyChangeControlDate;
    uint256 public notifyTerminationOfChangeDate;
    uint256 public changeControlDate;

    uint256 constant effectivePeriod = 2 * 365 days;
    uint256 constant terminationNoticePeriod = 60 days;
    uint256 constant changeInControlPeriod = 15 days;

    string public generation1Usage = "Carbon Capture";
    string[] public generation2Usage = ["Power Applications", "Hydrogen Applications"];
    string public patentOwnership;

    bool public generation1UsageCheck = false;
    bool public generation2UsageCheck = false;
    bool public writtenApproval = false;
    bool public changeControl = false;

    event SignAgreement();
    event StateTransition(State from, State to);
    event TerminateNotification();
    event AgreementExpired();
    event UsageRightsViolated();
    event ChangeOfControlHappened();
    event ChangeOfControlNotified();
    event TerminationNotified();
    event AgreementTerminated();

    constructor() {
        partyA = Party("EonMobil", msg.sender, false);
        partyB = Party("FuelCell Energy(FCE)", address(0), false);
        currentState = State.Draft;
    }

    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Not authorized: Only Party A allowed.");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Not authorized: Only Party B allowed.");
        _;
    }

    function setPartyBAddress(address _wallet) public {
        require(partyB.wallet == address(0), "Party B's address already set.");
        partyB.wallet = _wallet;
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
            emit SignAgreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function checkAgreementExpiration() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > executionDate + effectivePeriod, "Agreement period not ended yet.");
        
        patentOwnership = partyA.name;
        terminationDate = block.timestamp;
        currentState = State.Expired;

        emit AgreementExpired();
        emit StateTransition(State.Active, State.Expired);
    }

    function acquireWrittenApproval() public onlyPartyA {
        writtenApproval = true;
    }

    function checkUsageRights(bool _generation1UsageCheck, bool _generation2UsageCheck) public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(!_generation1UsageCheck || !_generation2UsageCheck || !writtenApproval, "Usage rights not violated.");

        terminationDate = block.timestamp;
        currentState = State.Violated;

        emit UsageRightsViolated();
        emit StateTransition(State.Active, State.Violated);
    }

    function happenChangeOfControl() public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        changeControl = true;
        changeControlDate = block.timestamp;

        emit ChangeOfControlHappened();
    }

    function notifyChangeOfControl() public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= changeControlDate + 1 days, "Notification period passed.");

        notifyChangeControlDate = block.timestamp;

        emit ChangeOfControlNotified();
    }

    function notifyTerminationOnChangeControl() public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        require(changeControl, "Change of control not happened.");

        notifyTerminationOfChangeDate = block.timestamp;

        emit TerminationNotified();
    }

    function terminateOnChangeOfControl() public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > notifyTerminationOfChangeDate + changeInControlPeriod, "Change control termination period not reached.");

        terminationDate = block.timestamp;
        currentState = State.Terminated;

        emit AgreementTerminated();
        emit StateTransition(State.Active, State.Terminated);
    }

    function terminateNotification() public {
        require(currentState == State.Active, "Invalid state transition.");
        
        if (msg.sender == partyA.wallet || msg.sender == partyB.wallet) {
            terminationNoticeDate = block.timestamp;
            emit TerminateNotification();
        } else {
            revert("Unauthorized party.");
        }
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
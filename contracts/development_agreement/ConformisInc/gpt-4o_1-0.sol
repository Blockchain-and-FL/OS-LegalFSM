// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { Draft, Active, Violated, Terminated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA = Party("Howmedica Osteonics Corp.", 0x123..., false);
    Party public partyB = Party("Conformis, Inc.", 0xABC..., false);

    uint256 public executionDate;
    uint256 public endDate;
    string[] public milestones = ["Milestone #1", "Milestone #2", "Milestone #3"];
    bool[] public milestoneCompletion = [false, false, false];
    bool public jointIPOwnership = false;
    bool public backgroundIPTransfer = false;
    uint256 public terminationNoticePeriod = 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated = false;
    bool public confidentialityBreach = false;
    bool public representationsValid = true;
    bool public warrantyValid = true;
    uint256 public violateDate;

    event SignAgreement();
    event CompleteMilestone(uint256 milestoneIndex);
    event NotifyTermination();
    event TerminateAgreement();
    event AssignBackgroundIP();
    event ConfidentialBreach();
    event BreachOfWarranty();
    event StateTransition(State from, State to);

    modifier onlyValidMilestone(uint256 milestoneIndex) {
        require(milestoneIndex < milestones.length, "Invalid milestone index.");
        require(!milestoneCompletion[milestoneIndex], "Milestone already completed.");
        _;
    }

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            for (uint256 i = 0; i < milestoneCompletion.length; i++) {
                milestoneCompletion[i] = false;
            }
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

        emit SignAgreement();
    }

    function completeMilestone(uint256 milestoneIndex) public onlyValidMilestone(milestoneIndex) {
        require(currentState == State.Active, "Invalid state transition.");
        milestoneCompletion[milestoneIndex] = true;
        emit CompleteMilestone(milestoneIndex);
    }

    function notifyTermination() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(!isTerminated, "Already terminated.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not given.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function assignBackgroundIP() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        
        bool allCompleted = true;
        for (uint256 i = 0; i < milestoneCompletion.length; i++) {
            if (!milestoneCompletion[i]) {
                allCompleted = false;
                break;
            }
        }
        require(allCompleted, "Not all milestones completed.");
        backgroundIPTransfer = true;
        jointIPOwnership = true;
        emit AssignBackgroundIP();
    }

    function confidentialBreach(bool breach1) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(breach1, "No breach detected.");
        confidentialityBreach = true;
        violateDate = block.timestamp;
        currentState = State.Violated;
        emit ConfidentialBreach();
        emit StateTransition(State.Active, State.Violated);
    }

    function breachOfWarranty(bool repsValid, bool warrantyVal) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(!repsValid || !warrantyVal, "No warranty or representation breach.");
        representationsValid = false;
        warrantyValid = false;
        violateDate = block.timestamp;
        currentState = State.Violated;
        emit BreachOfWarranty();
        emit StateTransition(State.Active, State.Violated);
    }
}

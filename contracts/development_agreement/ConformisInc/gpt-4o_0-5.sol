// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    string[] public milestones;
    bool[] public milestoneCompletion;
    bool public jointIPOwnership;
    bool public backgroundIPTransfer;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public confidentialityBreach;
    bool public representationsValid;
    bool public warrantyValid;
    uint256 public violateDate;

    event SignAgreement();
    event CompleteMilestone(uint256 milestoneIndex);
    event NotifyTermination();
    event TerminateAgreement();
    event AssignBackgroundIP();
    event ConfidentialBreach();
    event BreachOfWarranty();
    event StateTransition(State from, State to);

    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party("Howmedica Osteonics Corp.", _partyAWallet, false);
        partyB = Party("Conformis, Inc.", _partyBWallet, false);
        executionDate = 0;
        endDate = 0;
        milestones = ["Milestone #1", "Milestone #2", "Milestone #3"];
        milestoneCompletion = [false, false, false];
        jointIPOwnership = false;
        backgroundIPTransfer = false;
        terminationNoticePeriod = 30 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        isTerminated = false;
        confidentialityBreach = false;
        representationsValid = true;
        warrantyValid = true;
        violateDate = 0;
        currentState = State.Draft;
    }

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
            for (uint i = 0; i < milestoneCompletion.length; i++) {
                milestoneCompletion[i] = false;
            }
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

        emit SignAgreement();
    }

    function completeMilestone(uint256 milestoneIndex) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(milestoneIndex < milestoneCompletion.length, "Invalid milestone index.");
        require(!milestoneCompletion[milestoneIndex], "Milestone already completed.");

        milestoneCompletion[milestoneIndex] = true;
        emit CompleteMilestone(milestoneIndex);
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(!isTerminated, "Already terminated.");

        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public onlyParty {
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
        
        bool allMilestonesCompleted = true;
        for (uint i = 0; i < milestoneCompletion.length; i++) {
            if (!milestoneCompletion[i]) {
                allMilestonesCompleted = false;
                break;
            }
        }
        require(allMilestonesCompleted, "Not all milestones completed.");

        backgroundIPTransfer = true;
        jointIPOwnership = true;
        emit AssignBackgroundIP();
    }

    function confidentialBreach(bool breach1) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(breach1, "Breach condition not met.");

        confidentialityBreach = true;
        violateDate = block.timestamp;
        currentState = State.Violated;
        emit ConfidentialBreach();
        emit StateTransition(State.Active, State.Violated);
    }

    function breachOfWarranty(bool _representationsValid, bool _warrantyValid) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(!_representationsValid || !_warrantyValid, "Breach condition not met.");

        representationsValid = false;
        warrantyValid = false;
        violateDate = block.timestamp;
        currentState = State.Violated;
        emit BreachOfWarranty();
        emit StateTransition(State.Active, State.Violated);
    }
}
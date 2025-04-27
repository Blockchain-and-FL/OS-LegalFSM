// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {
    enum State { Draft, Active, Violated, Terminated }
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
    uint256[] public milestoneCompletion;
    bool public jointIPOwnership;
    bool public backgroundIPTransfer;
    bool public isTerminated;
    bool public confidentialityBreach;
    bool public representationsValid;
    bool public warrantyValid;
    uint256 public violateDate;

    uint256 public constant terminationNoticePeriod = 30 days;
    string[] public milestones;

    event StateTransition(State from, State to);
    event SignAgreement();
    event CompleteMilestone(uint256 milestoneIndex);
    event NotifyTermination();
    event TerminateAgreement();
    event AssignBackgroundIP();
    event ConfidentialBreach();
    event BreachOfWarranty();

    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party("Howmedica Osteonics Corp.", _partyAWallet, false);
        partyB = Party("Conformis, Inc.", _partyBWallet, false);
        representationsValid = true;
        warrantyValid = true;
        milestones = ["Milestone #1", "Milestone #2", "Milestone #3"];
        milestoneCompletion = new uint256[](milestones.length);
        currentState = State.Draft;
    }

    modifier onlyInState(State requiredState) {
        require(currentState == requiredState, "Invalid state transition.");
        _;
    }

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    function signAgreement() public onlyInState(State.Draft) onlyParty {
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            for (uint256 i = 0; i < milestoneCompletion.length; i++) {
                milestoneCompletion[i] = 0;
            }
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

        emit SignAgreement();
    }

    function completeMilestone(uint256 milestoneIndex) public onlyInState(State.Active) onlyParty {
        require(milestoneIndex < milestoneCompletion.length, "Invalid milestone index.");
        require(milestoneCompletion[milestoneIndex] == 0, "Milestone already completed.");

        milestoneCompletion[milestoneIndex] = 1;
        emit CompleteMilestone(milestoneIndex);
    }

    function notifyTermination() public onlyInState(State.Active) onlyParty {
        require(!isTerminated, "Agreement already terminated.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public onlyInState(State.Active) onlyParty {
        require(terminationNoticeDate != 0, "Termination notice not provided.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination notice period not elapsed.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function assignBackgroundIP() public onlyInState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        
        bool allMilestonesCompleted = true;
        for (uint256 i = 0; i < milestoneCompletion.length; i++) {
            if (milestoneCompletion[i] == 0) {
                allMilestonesCompleted = false;
                break;
            }
        }
        require(allMilestonesCompleted, "Not all milestones completed.");
        
        backgroundIPTransfer = true;
        jointIPOwnership = true;
        emit AssignBackgroundIP();
    }

    function confidentialBreach(bool breach1) public onlyInState(State.Active) onlyParty {
        require(breach1, "No breach occurred.");

        confidentialityBreach = true;
        violateDate = block.timestamp;
        currentState = State.Violated;
        emit ConfidentialBreach();
        emit StateTransition(State.Active, State.Violated);
    }

    function breachOfWarranty(bool _representationsValid, bool _warrantyValid) public onlyInState(State.Active) onlyParty {
        require(!_representationsValid || !_warrantyValid, "No warranty breach present.");

        representationsValid = false;
        warrantyValid = false;
        violateDate = block.timestamp;
        currentState = State.Violated;
        emit BreachOfWarranty();
        emit StateTransition(State.Active, State.Violated);
    }
}
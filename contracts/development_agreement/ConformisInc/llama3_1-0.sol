pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated }

    address public partyA;
    address public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint public executionDate;
    uint public endDate;
    string[] public milestones;
    bool[] public milestoneCompletion;
    bool public jointIPOwnership;
    bool public backgroundIPTransfer;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    bool public confidentialityBreach;
    bool public representationsValid;
    bool public warrantyValid;
    uint public violateDate;

    State public currentState;

    event sign_agreement(address indexed actor);
    event complete_milestone(uint indexed milestoneIndex);
    event notify_termination();
    event terminate_agreement();
    event assign_background_ip();
    event confidential_breach();
    event breach_of_warranty();
    event StateTransition(State from, State to);

    constructor() {
        partyAName = "Howmedica Osteonics Corp.";
        partyBName = "Conformis, Inc.";
        partyA = msg.sender;
        partyB = msg.sender; // assume same wallet for simplicity
        milestones = ["Milestone #1", "Milestone #2", "Milestone #3"];
        milestoneCompletion = [false, false, false];
        currentState = State.draft;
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
            for (uint i = 0; i < milestoneCompletion.length; i++) {
                milestoneCompletion[i] = false;
            }
        }
        currentState = State.active;
        emit sign_agreement(msg.sender);
        emit StateTransition(State.draft, State.active);
    }

    function completeMilestone(uint milestoneIndex) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(milestoneIndex >= 0 && milestoneIndex < milestones.length, "Invalid milestone index.");
        require(!milestoneCompletion[milestoneIndex], "Milestone already completed.");
        milestoneCompletion[milestoneIndex] = true;
        emit complete_milestone(milestoneIndex);
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!isTerminated, "Already terminated.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not sent.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function assignBackgroundIP() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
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
        emit assign_background_ip();
    }

    function confidentialBreach(bool breach1) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(breach1, "No breach occurred.");
        confidentialityBreach = true;
        violateDate = block.timestamp;
        currentState = State.violated;
        emit confidential_breach();
        emit StateTransition(State.active, State.violated);
    }

    function breachOfWarranty(bool representationsValid, bool warrantyValid) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!(representationsValid && warrantyValid), "No breach occurred.");
        representationsValid = false;
        warrantyValid = false;
        violateDate = block.timestamp;
        currentState = State.violated;
        emit breach_of_warranty();
        emit StateTransition(State.active, State.violated);
    }
}

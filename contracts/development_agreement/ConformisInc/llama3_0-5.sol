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

    event sign_agreement();
    event complete_milestone(uint indexed milestoneIndex);
    event notify_termination();
    event terminate_agreement();
    event assign_background_ip();
    event confidential_breach();
    event breach_of_warranty();
    event StateTransition(State prevState, State nextState);

    constructor() {
        partyAName = "Howmedica Osteonics Corp.";
        partyBName = "Conformis, Inc.";
        partyASigned = false;
        partyBSigned = false;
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
        emit sign_agreement();
        if (partyASigned && partyBSigned) {
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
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
        require(!isTerminated, "Agreement already terminated.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not sent.");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit terminate_agreement();
        currentState = State.terminated;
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
        emit confidential_breach();
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
    }

    function breachOfWarranty(bool representationsValid_, bool warrantyValid_) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!representationsValid_ || !warrantyValid_, "No breach occurred.");
        representationsValid = representationsValid_;
        warrantyValid = warrantyValid_;
        violateDate = block.timestamp;
        emit breach_of_warranty();
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
    }
}

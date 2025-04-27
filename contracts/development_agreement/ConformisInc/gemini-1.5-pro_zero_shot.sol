pragma solidity ^0.8.0;

contract Agreement {

    struct Party {
        string name;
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
    uint256 public terminationNoticePeriod = 30 days; // 30 days in seconds
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public confidentialityBreach;
    bool public representationsValid;
    bool public warrantyValid;
    uint256 public violateDate;

    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    event StateChanged(State newState);
    event MilestoneCompleted(uint256 milestoneIndex);
    event TerminationNotified();
    event AgreementTerminated();
    event BackgroundIPAssigned();
    event ConfidentialityBreachOccurred();
    event WarrantyBreached();
    event AgreementSigned();


    constructor() {
        partyA.name = "Howmedica Osteonics Corp.";
        partyB.name = "Conformis, Inc.";
        milestones = ["Milestone #1", "Milestone #2", "Milestone #3"];
        milestoneCompletion = new bool[](milestones.length);
        representationsValid = true;
        warrantyValid = true;
        currentState = State.Draft;
        emit StateChanged(State.Draft);
    }


    function signAgreement() external {
        require(currentState == State.Draft, "Agreement not in draft state");

        if (msg.sender == partyA.name) {  // Requires some form of identify verification in a real-world scenario.
            partyA.signed = true;
        } else if (msg.sender == partyB.name) { // Requires some form of identify verification in a real-world scenario.
            partyB.signed = true;
        } else {
            revert("Invalid signer");
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            for (uint i = 0; i < milestoneCompletion.length; i++) {
                milestoneCompletion[i] = false;
            }
            currentState = State.Active;
            emit StateChanged(State.Active);
             emit AgreementSigned();
        }
    }


    function completeMilestone(uint256 _milestoneIndex) external {
        require(currentState == State.Active, "Agreement not in active state");
        require(_milestoneIndex < milestones.length, "Invalid milestone index");
        require(!milestoneCompletion[_milestoneIndex], "Milestone already completed");

        milestoneCompletion[_milestoneIndex] = true;
        emit MilestoneCompleted(_milestoneIndex);
    }


    function notifyTermination() external {
        require(currentState == State.Active, "Agreement not in active state");
        require(!isTerminated, "Agreement already terminated");

        terminationNoticeDate = block.timestamp;
        emit TerminationNotified();
    }



    function terminateAgreement() external {
        require(currentState == State.Active, "Agreement not in active state");
        require(terminationNoticeDate != 0, "Termination notice not given");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateChanged(State.Terminated);
        emit AgreementTerminated();
    }


    function assignBackgroundIP() external {
        require(currentState == State.Active, "Agreement not in active state");
        require(msg.sender == partyB.name, "Only party B can assign background IP"); // Requires some form of identify verification
        bool allMilestonesCompleted = true;
        for (uint i = 0; i < milestoneCompletion.length; i++) {
            if (!milestoneCompletion[i]) {
                allMilestonesCompleted = false;
                break;
            }
        }
        require(allMilestonesCompleted, "Not all milestones completed");

        backgroundIPTransfer = true;
        jointIPOwnership = true;
        emit BackgroundIPAssigned();
    }

    function confidentialBreach(bool _breach1) external {
        require(currentState == State.Active, "Agreement not in active state");
        require(_breach1, "No breach provided");

        confidentialityBreach = true;
        violateDate = block.timestamp;
        currentState = State.Violated;
        emit StateChanged(State.Violated);
        emit ConfidentialityBreachOccurred();

    }

    function breachOfWarranty(bool _representationsValid, bool _warrantyValid) external {
        require(currentState == State.Active, "Agreement not in active state");
        require(!_representationsValid || !_warrantyValid, "No breach provided");

        representationsValid = false; 
        warrantyValid = false;
        violateDate = block.timestamp;
        currentState = State.Violated;
        emit StateChanged(State.Violated);
        emit WarrantyBreached();
    }


}
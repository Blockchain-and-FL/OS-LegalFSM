pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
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
    uint256 public terminationNoticePeriod = 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public confidentialityBreach;
    bool public representationsValid;
    bool public warrantyValid;
    uint256 public violateDate;

    event StateTransition(State from, State to);
    event sign_agreement();
    event complete_milestone(uint256 milestoneIndex);
    event notify_termination();
    event terminate_agreement();
    event assign_background_ip();
    event confidential_breach();
    event breach_of_warranty();


    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA.name = "Howmedica Osteonics Corp.";
        partyB.name = "Conformis, Inc.";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        milestones = ["Milestone #1", "Milestone #2", "Milestone #3"];
        milestoneCompletion = [false, false, false];
        representationsValid = true;
        warrantyValid = true;
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        } else {
            revert("Unauthorized party.");
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            for (uint i = 0; i < milestoneCompletion.length; i++) {
                milestoneCompletion[i] = false;
            }
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function completeMilestone(uint256 milestoneIndex) public {
        require(currentState == State.active, "Invalid state transition.");
        require(milestoneIndex < milestones.length, "Invalid milestone index.");
        require(!milestoneCompletion[milestoneIndex], "Milestone already completed.");
        milestoneCompletion[milestoneIndex] = true;
        emit complete_milestone(milestoneIndex);
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(!isTerminated, "Agreement already terminated.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not given.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function assignBackgroundIP() public {
        require(currentState == State.active, "Invalid state transition.");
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
        emit assign_background_ip();
    }

    function confidentialBreach(bool breach1) public {
        require(currentState == State.active, "Invalid state transition.");
        require(breach1, "No breach reported.");
        confidentialityBreach = true;
        violateDate = block.timestamp;
        currentState = State.violated;
        emit confidential_breach();
        emit StateTransition(State.active, State.violated);

    }

    function breachOfWarranty(bool _representationsValid, bool _warrantyValid) public {
        require(currentState == State.active, "Invalid state transition.");
        require(!_representationsValid || !_warrantyValid, "No breach reported.");

        representationsValid = false;
        warrantyValid = false;
        violateDate = block.timestamp;
        currentState = State.violated;
        emit breach_of_warranty();
        emit StateTransition(State.active, State.violated);
    }


}
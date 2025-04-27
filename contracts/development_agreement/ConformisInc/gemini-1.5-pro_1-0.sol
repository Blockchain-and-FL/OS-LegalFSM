pragma solidity ^0.8.0;

enum State { draft, active, terminated, violated }

contract Agreement {

    address public immutable partyA;
    address public immutable partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint256 public executionDate;
    uint256 public endDate;
    string[] public milestones;
    bool[] public milestoneCompletion;
    bool public jointIPOwnership;
    bool public backgroundIPTransfer;
    uint256 public constant terminationNoticePeriod = 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public confidentialityBreach;
    bool public representationsValid;
    bool public warrantyValid;
    uint256 public violateDate;
    State public currentState;


    event StateTransition(State from, State to);
    event sign_agreement();
    event complete_milestone(uint256 milestoneIndex);
    event notify_termination();
    event terminate_agreement();
    event assign_background_ip();
    event confidential_breach();
    event breach_of_warranty();
    event make_payment();



    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        partyAName = "Howmedica Osteonics Corp.";
        partyBName = "Conformis, Inc.";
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
            currentState = State.active;
            emit StateTransition(State.draft, State.active);

        }

        emit sign_agreement();

    }

    function completeMilestone(uint256 milestoneIndex) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(milestoneIndex < milestones.length, "Invalid milestone index.");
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
        require(terminationNoticeDate != 0, "Termination notice not given.");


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
        require(breach1, "No breach reported.");

        confidentialityBreach = true;
        violateDate = block.timestamp;
        currentState = State.violated;
        emit confidential_breach();
        emit StateTransition(State.active, State.violated);


    }


    function breachOfWarranty(bool _representationsValid, bool _warrantyValid) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!_representationsValid || !_warrantyValid, "No breach reported.");

        representationsValid = false;
        warrantyValid = false;
        violateDate = block.timestamp;
        currentState = State.violated;
        emit breach_of_warranty();

        emit StateTransition(State.active, State.violated);

    }


    function addMilestone(string memory _milestone) public {
        require(currentState == State.draft, "Can only add milestones in draft state.");
         require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        milestones.push(_milestone);
        milestoneCompletion.push(false);
    }
     function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

}
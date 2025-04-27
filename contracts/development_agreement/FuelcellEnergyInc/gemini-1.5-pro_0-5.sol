pragma solidity ^0.8.0;

enum State { draft, active, terminated, violated, expired }

contract FSMContract {

    address public partyA;
    string public partyAName;
    bool public partyASigned;

    address public partyB;
    string public partyBName;
    bool public partyBSigned;

    uint256 public executionDate;
    uint256 public effectivePeriod;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;

    string public generation1Usage;
    string[] public generation2Usage;
    bool public generation1UsageCheck;
    bool public generation2UsageCheck;
    bool public writtenApproval;
    string public patentOwnership;
    uint256 public changeInControlPeriod;
    bool public changeControl;
    uint256 public changeControlDate;
    uint256 public notifyChangeControlDate;
    uint256 public notifyTerminationOfChangeDate;


    State public currentState;

    event StateTransition(State from, State to);
    event sign_agreement();
    event check_agreement_expiration();
    event acquire_written_approval();
    event check_usage_rights();
    event happen_change_of_control();
    event notify_change_of_control();
    event notify_termination_on_change_control();
    event terminate_on_change_of_control();
    event terminate_notification();
    event terminate_agreement();


    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyAName = "EonMobil";
        partyB = _partyB;
        partyBName = "FuelCell Energy(FCE)";
        effectivePeriod = 2 * 365 days;
        terminationNoticePeriod = 60 days;
        generation1Usage = "Carbon Capture";
        generation2Usage = ["Power Applications", "Hydrogen Applications"];
        patentOwnership = partyAName;
        changeInControlPeriod = 15 days;
        currentState = State.draft;
    }

    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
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
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function checkAgreementExpiration() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > executionDate + effectivePeriod, "Agreement not expired yet.");

        patentOwnership = partyAName;
        terminationDate = block.timestamp;
        currentState = State.expired;
        emit check_agreement_expiration();
        emit StateTransition(State.active, State.expired);
    }

    function acquireWrittenApproval(bool _writtenApproval) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");

        writtenApproval = _writtenApproval;
        emit acquire_written_approval();
    }

    function checkUsageRights(bool _generation1UsageCheck, bool _generation2UsageCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require((!_generation1UsageCheck || !_generation2UsageCheck) || !writtenApproval, "Usage rights are valid.");

        terminationDate = block.timestamp;
        currentState = State.violated;
        emit check_usage_rights();
        emit StateTransition(State.active, State.violated);
    }

    function happenChangeOfControl() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");

        changeControl = true;
        changeControlDate = block.timestamp;
        emit happen_change_of_control();
    }

    function notifyChangeOfControl() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= changeControlDate + 1 days, "Notification period expired.");

        notifyChangeControlDate = block.timestamp;
        emit notify_change_of_control();
    }

    function notifyTerminationOnChangeControl() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(changeControl, "Change of control has not happened.");

        notifyTerminationOfChangeDate = block.timestamp;
        emit notify_termination_on_change_control();
    }

    function terminateOnChangeControl() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > notifyTerminationOfChangeDate + changeInControlPeriod, "Termination period not reached.");

        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_on_change_of_control();
        emit StateTransition(State.active, State.terminated);
    }

    function terminateNotification() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");

        terminationNoticeDate = block.timestamp;
        emit terminate_notification();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination period not reached.");

        patentOwnership = partyAName;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }
}
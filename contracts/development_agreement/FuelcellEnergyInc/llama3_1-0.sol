pragma solidity ^0.8.0;

contract AgreementContract {
    enum State { draft, active, expired, terminated, violated }
    enum Party { partyA, partyB }

    address payable public partyA;
    address payable public partyB;

    string public partyAName;
    string public partyBName;

    bool public partyASigned;
    bool public partyBSigned;

    uint public executionDate;
    uint public effectivePeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;

    string public generation1Usage;
    string[] public generation2Usage;
    bool public generation1UsageCheck;
    bool public generation2UsageCheck;
    bool public writtenApproval;

    string public patentOwnership;
    uint public changeInControlPeriod;
    bool public changeControl;
    uint public changeControlDate;
    uint public notifyChangeControlDate;
    uint public notifyTerminationOfChangeDate;

    constructor(string memory _partyAName, string memory _partyBName) {
        partyAName = _partyAName;
        partyBName = _partyBName;
        partyA = payable(msg.sender);
        partyB = payable(msg.sender);
        currentState = State.draft;
    }

    function signAgreement(Party actor) public {
        require(currentState == State.draft, "Invalid state transition.");
        if (actor == Party.partyA) {
            require(msg.sender == partyA, "Unauthorized party.");
            partyASigned = true;
        } else if (actor == Party.partyB) {
            require(msg.sender == partyB, "Unauthorized party.");
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
        }
        currentState = State.active;
        emit sign_agreement(actor);
        emit StateTransition(State.draft, State.active);
    }

    function checkAgreementExpiration() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= executionDate + effectivePeriod, "Agreement not expired.");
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
        emit acquire_written_approval(_writtenApproval);
    }

    function checkUsageRights(bool _generation1UsageCheck, bool _generation2UsageCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        generation1UsageCheck = _generation1UsageCheck;
        generation2UsageCheck = _generation2UsageCheck;
        if (!(_generation1UsageCheck && _generation2UsageCheck) || !writtenApproval) {
            terminationDate = block.timestamp;
            currentState = State.violated;
            emit check_usage_rights(_generation1UsageCheck, _generation2UsageCheck);
            emit StateTransition(State.active, State.violated);
        }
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
        require(block.timestamp <= changeControlDate + 1 days, "Notification time passed.");
        notifyChangeControlDate = block.timestamp;
        emit notify_change_of_control();
    }

    function notifyTerminationOnChangeControl() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(changeControl, "No change of control.");
        notifyTerminationOfChangeDate = block.timestamp;
        emit notify_termination_on_change_control();
    }

    function terminateOnChangeOfControl() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= notifyTerminationOfChangeDate + 15 days, "Termination time not reached.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_on_change_of_control();
        emit StateTransition(State.active, State.terminated);
    }

    function terminateNotification() public {
        require(currentState == State.active, "Invalid state transition.");
        terminationNoticeDate = block.timestamp;
        emit terminate_notification();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination time not reached.");
        patentOwnership = partyAName;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        // implement safe transfer logic
    }

    event sign_agreement(Party actor);
    event acquire_written_approval(bool writtenApproval);
    event check_agreement_expiration();
    event check_usage_rights(bool generation1UsageCheck, bool generation2UsageCheck);
    event happen_change_of_control();
    event notify_change_of_control();
    event notify_termination_on_change_control();
    event terminate_on_change_of_control();
    event terminate_notification();
    event terminate_agreement();
    event StateTransition(State from, State to);
}

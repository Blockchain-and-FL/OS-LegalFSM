pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, expired, terminated, violated }

    address public partyA;
    address public partyB;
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

    State public currentState;

    event sign_agreement(address indexed actor);
    event check_agreement_expiration();
    event acquire_written_approval(bool writtenApprovalResult);
    event check_usage_rights(bool generation1UsageCheckResult, bool generation2UsageCheckResult);
    event happen_change_of_control();
    event notify_change_of_control();
    event notify_termination_on_change_control();
    event terminate_on_change_of_control();
    event terminate_notification();
    event terminate_agreement();
    event StateTransition(State from, State to);

    constructor() {
        partyA = payable(address(uint160(uint256(keccak256(abi.encodePacked("EonMobil"))))));
        partyB = payable(address(uint160(uint256(keccak256(abi.encodePacked("FuelCell Energy(FCE)"))))));
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        effectivePeriod = 2 * 365 days;
        terminationNoticePeriod = 60 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        generation1Usage = "Carbon Capture";
        generation2Usage = ["Power Applications", "Hydrogen Applications"];
        generation1UsageCheck = false;
        generation2UsageCheck = false;
        writtenApproval = false;
        patentOwnership = "EonMobil";
        changeInControlPeriod = 15 days;
        changeControl = false;
        changeControlDate = 0;
        notifyChangeControlDate = 0;
        notifyTerminationOfChangeDate = 0;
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
        }
        currentState = State.active;
        emit sign_agreement(msg.sender);
        emit StateTransition(State.draft, State.active);
    }

    function checkAgreementExpiration() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= executionDate + effectivePeriod, "Agreement has not expired.");
        patentOwnership = "EonMobil";
        terminationDate = block.timestamp;
        currentState = State.expired;
        emit check_agreement_expiration();
        emit StateTransition(State.active, State.expired);
    }

    function acquireWrittenApproval(bool writtenApprovalResult) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        writtenApproval = writtenApprovalResult;
        emit acquire_written_approval(writtenApprovalResult);
    }

    function checkUsageRights(bool generation1UsageCheckResult, bool generation2UsageCheckResult) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        generation1UsageCheck = generation1UsageCheckResult;
        generation2UsageCheck = generation2UsageCheckResult;
        if (!(generation1UsageCheck || generation2UsageCheck) || !writtenApproval) {
            terminationDate = block.timestamp;
            currentState = State.violated;
        }
        emit check_usage_rights(generation1UsageCheckResult, generation2UsageCheckResult);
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
        require(block.timestamp >= notifyTerminationOfChangeDate + 15 days, "Termination time passed.");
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
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination time passed.");
        patentOwnership = "EonMobil";
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }
}

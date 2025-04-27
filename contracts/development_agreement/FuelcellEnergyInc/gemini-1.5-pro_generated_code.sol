 pragma solidity ^0.8.0;

enum State { draft, active, terminated, violated, expired }

contract PatentLicenseAgreement {
    address payable public partyA;
    address payable public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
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
    bool private locked;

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


    constructor(address payable _partyA, address payable _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        partyAName = "EonMobil";
        partyBName = "FuelCell Energy(FCE)";
        effectivePeriod = 2 * 365 days;
        terminationNoticePeriod = 60 days;
        changeInControlPeriod = 15 days;
        patentOwnership = partyAName;
        currentState = State.draft;
        executionDate = block.timestamp + 116 days; // Stand-in for Oct 31, 2019.  A real contract would NOT hardcode.
    }

    modifier nonReentrant() {
        require(!locked, "Reentrant call");
        locked = true;
        _;
        locked = false;
    }

    modifier inState(State _state) {
        require(currentState == _state, "Invalid state");
        _;
    }

    modifier onlyPartyA() {
        require(msg.sender == partyA, "Unauthorized party.");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Unauthorized party.");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        _;
    }

    function safeTransfer(address payable _to, uint256 _amount) internal { // Stand-in for actual safe transfer mechanism. Replace as needed.
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

    function signAgreement() public onlyEitherParty inState(State.draft) nonReentrant {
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


    function checkAgreementExpiration() public inState(State.active) nonReentrant {
        require(block.timestamp >= executionDate + effectivePeriod, "Agreement not expired yet.");
        patentOwnership = partyAName;
        terminationDate = block.timestamp;
        currentState = State.expired;
        emit StateTransition(State.active, State.expired);
        emit check_agreement_expiration();
    }

    function acquireWrittenApproval(bool _writtenApproval) public onlyPartyA inState(State.active) nonReentrant {
        writtenApproval = _writtenApproval;
        emit acquire_written_approval();
    }


    function checkUsageRights(bool _generation1UsageCheck, bool _generation2UsageCheck) public onlyPartyB inState(State.active) nonReentrant {
        require((!_generation1UsageCheck || !_generation2UsageCheck) || !writtenApproval, "Usage rights are valid.");
        terminationDate = block.timestamp;
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit check_usage_rights();

    }

    function happenChangeOfControl() public onlyPartyB inState(State.active) nonReentrant {
        changeControl = true;
        changeControlDate = block.timestamp;
        emit happen_change_of_control();
    }

    function notifyChangeOfControl() public onlyPartyB inState(State.active) nonReentrant {
        require(block.timestamp <= changeControlDate + 1 days, "Notification period expired.");
        notifyChangeControlDate = block.timestamp;
        emit notify_change_of_control();
    }


    function notifyTerminationOnChangeControl() public onlyPartyA inState(State.active) nonReentrant {
        require(changeControl, "No change of control occurred.");
        notifyTerminationOfChangeDate = block.timestamp;
        emit notify_termination_on_change_control();

    }


    function terminateOnChangeOfControl() public onlyPartyB inState(State.active) nonReentrant {
        require(block.timestamp >= notifyTerminationOfChangeDate + changeInControlPeriod, "Termination period not reached.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit terminate_on_change_of_control();

    }

    function terminateNotification() public onlyEitherParty inState(State.active) nonReentrant {
        terminationNoticeDate = block.timestamp;
        emit terminate_notification();

    }

    function terminateAgreement() public inState(State.active) nonReentrant {
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination period not reached.");
        patentOwnership = partyAName;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit terminate_agreement();
    }
}

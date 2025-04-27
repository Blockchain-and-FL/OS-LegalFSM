// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated, expired }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public effectivePeriod;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;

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
    uint256 public terminationDate;

    bool private locked;

    event sign_agreement();
    event StateTransition(State from, State to);
    event check_agreement_expiration();
    event acquire_written_approval();
    event check_usage_rights();
    event notify_change_of_control();
    event happen_change_of_control();
    event notify_termination_on_change_control();
    event terminate_on_change_of_control();
    event terminate_notification();
    event terminate_agreement();

    constructor(address payable _partyA, address payable _partyB) {
        partyA.wallet = _partyA;
        partyA.name = "EonMobil";
        partyB.wallet = _partyB;
        partyB.name = "FuelCell Energy(FCE)";
        effectivePeriod = 2 * 365 days;
        terminationNoticePeriod = 60 days;
        generation1Usage = "Carbon Capture";
        generation2Usage = ["Power Applications", "Hydrogen Applications"];
        patentOwnership = partyA.name;
        changeInControlPeriod = 15 days;
        currentState = State.draft;
    }

    modifier inState(State _state) {
        require(currentState == _state, "Invalid state for this action.");
        _;
    }

    modifier nonReentrant() {
        require(!locked, "Reentrancy detected.");
        locked = true;
        _;
        locked = false;
    }


    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }


    function signAgreement() public inState(State.draft) nonReentrant {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }

        emit sign_agreement();
    }


    function checkAgreementExpiration() public inState(State.active) nonReentrant {
        require(block.timestamp > executionDate + effectivePeriod, "Agreement not expired yet.");
        patentOwnership = partyA.name;
        terminationDate = block.timestamp;
        currentState = State.expired;
        emit check_agreement_expiration();
        emit StateTransition(State.active, State.expired);
    }

    function acquireWrittenApproval(bool _writtenApproval) public inState(State.active) nonReentrant {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        writtenApproval = _writtenApproval;
        emit acquire_written_approval();
    }

    function checkUsageRights(bool _generation1UsageCheck, bool _generation2UsageCheck) public inState(State.active) nonReentrant {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require((!_generation1UsageCheck || !_generation2UsageCheck) || !writtenApproval, "Usage rights are valid.");
        terminationDate = block.timestamp;
        currentState = State.violated;
        emit check_usage_rights();
        emit StateTransition(State.active, State.violated);
    }

    function happenChangeOfControl() public inState(State.active) nonReentrant {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        changeControl = true;
        changeControlDate = block.timestamp;
        emit happen_change_of_control();

    }

    function notifyChangeOfControl() public inState(State.active) nonReentrant {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= changeControlDate + 1 days, "Notification period passed.");
        notifyChangeControlDate = block.timestamp;
        emit notify_change_of_control();
    }


    function notifyTerminationOnChangeControl() public inState(State.active) nonReentrant {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(changeControl, "No change of control happened.");
        notifyTerminationOfChangeDate = block.timestamp;
        emit notify_termination_on_change_control();
    }

    function terminateOnChangeOfControl() public inState(State.active) nonReentrant {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > notifyTerminationOfChangeDate + changeInControlPeriod, "Termination period not reached.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_on_change_of_control();
        emit StateTransition(State.active, State.terminated);

    }

    function terminateNotification() public inState(State.active) nonReentrant {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        terminationNoticeDate = block.timestamp;
        emit terminate_notification();

    }

    function terminateAgreement() public inState(State.active) nonReentrant {
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination notice period not over.");

        patentOwnership = partyA.name;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }
}

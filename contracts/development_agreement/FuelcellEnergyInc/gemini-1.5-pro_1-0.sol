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
    uint256 public arrivalDate; // Placeholder, not used in this FSM
    uint256 public amount; // Placeholder, not used in this FSM
    uint256 public paymentDate; // Placeholder, not used in this FSM



    constructor(address _partyAAddress, address _partyBAddress) {
        partyA.name = "EonMobil";
        partyB.name = "FuelCell Energy(FCE)";
        partyA.wallet = _partyAAddress;
        partyB.wallet = _partyBAddress;
        executionDate = block.timestamp; // Placeholder. Should be parsed from "2019-10-31" in a real application.
        effectivePeriod = 2 * 365 days;
        terminationNoticePeriod = 60 days;
        generation1Usage = "Carbon Capture";
        generation2Usage = ["Power Applications", "Hydrogen Applications"]; 
        patentOwnership = partyA.name;
        changeInControlPeriod = 15 days;
        currentState = State.draft;
    }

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
    event make_payment(); // Placeholder, not used in this FSM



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
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function checkAgreementExpiration() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > executionDate + effectivePeriod, "Agreement not yet expired.");
        patentOwnership = partyA.name;
        terminationDate = block.timestamp;
        currentState = State.expired;
        emit check_agreement_expiration();
        emit StateTransition(State.active, State.expired);
    }


    function acquireWrittenApproval(bool _writtenApproval) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        writtenApproval = _writtenApproval;
        emit acquire_written_approval();
    }


    function checkUsageRights(bool _generation1UsageCheck, bool _generation2UsageCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require((!_generation1UsageCheck || !_generation2UsageCheck) || !writtenApproval, "Usage rights are valid.");
        terminationDate = block.timestamp;
        currentState = State.violated;
        emit check_usage_rights();
        emit StateTransition(State.active, State.violated);

    }


    function happenChangeOfControl() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        changeControl = true;
        changeControlDate = block.timestamp;
        emit happen_change_of_control();
    }

    function notifyChangeOfControl() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= changeControlDate + 1 days, "Notification period expired.");
        notifyChangeControlDate = block.timestamp;
        emit notify_change_of_control();
    }

    function notifyTerminationOnChangeControl() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(changeControl, "Change of control has not happened.");
        notifyTerminationOfChangeDate = block.timestamp;
        emit notify_termination_on_change_control();
    }

    function terminateOnChangeControl() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > notifyTerminationOfChangeDate + changeInControlPeriod , "Termination period not reached.");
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
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination period not reached.");
        patentOwnership = partyA.name;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }


    // Placeholder. Not used
    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

   
}
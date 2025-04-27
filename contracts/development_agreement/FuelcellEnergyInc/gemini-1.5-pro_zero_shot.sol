pragma solidity ^0.8.0;

contract Agreement {

    struct Party {
        string name;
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



    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    event StateChanged(State newState);
    event AgreementSigned(address indexed party);
    event WrittenApprovalAcquired(bool approved);
    event UsageRightsChecked(bool gen1Check, bool gen2Check);
    event ChangeOfControlHappened();
    event ChangeOfControlNotified();
    event TerminationOnChangeControlNotified();
    event TerminationNotification();



    constructor() {
        partyA.name = "EonMobil";
        partyB.name = "FuelCell Energy(FCE)";
        generation1Usage = "Carbon Capture";
        generation2Usage = ["Power Applications", "Hydrogen Applications"];
        patentOwnership = partyA.name;
        effectivePeriod = 2 * 365 days;
        terminationNoticePeriod = 60 days;
        changeInControlPeriod = 15 days;
        currentState = State.Draft;
        emit StateChanged(State.Draft);

    }

    modifier onlyParty(address _party) {
        require(_party == msg.sender, "Not authorized");
        _;
    }

    function signAgreement() public onlyParty(msg.sender) {
        require(currentState == State.Draft, "Agreement not in draft state");

        if (msg.sender == address(this)){ // Placeholder:  Needs a way to identify partyA and partyB addresses. 
            partyA.signed = true;
        } else { // Assumed PartyB address for simplicity. Real implementation needs a robust address check.
            partyB.signed = true;
        }
        emit AgreementSigned(msg.sender);


        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            currentState = State.Active;
            emit StateChanged(State.Active);
        }


    }

    function checkAgreementExpiration() public {
        require(currentState == State.Active, "Agreement not in active state");
        require(block.timestamp > executionDate + effectivePeriod, "Agreement not expired");

        patentOwnership = partyA.name;
        terminationDate = block.timestamp;
        currentState = State.Expired;
        emit StateChanged(State.Expired); // Assuming Expired is a valid state
    }


    function acquireWrittenApproval(bool _writtenApproval) public onlyParty(address(this)) { // Placeholder address for partyA
        require(currentState == State.Active, "Agreement not in active state");
        writtenApproval = _writtenApproval;
        emit WrittenApprovalAcquired(_writtenApproval);
    }





    function checkUsageRights(bool _generation1UsageCheck, bool _generation2UsageCheck) public { // Assumed PartyB can call
        require(currentState == State.Active, "Agreement not in active state");
        require(msg.sender == address(this), "Not Party B"); // Placeholder.

        generation1UsageCheck = _generation1UsageCheck;
        generation2UsageCheck = _generation2UsageCheck;
        emit UsageRightsChecked(_generation1UsageCheck, _generation2UsageCheck);


        if((!_generation1UsageCheck || !_generation2UsageCheck) || !writtenApproval) {
            terminationDate = block.timestamp;
            currentState = State.Violated;
            emit StateChanged(State.Violated);
        }
    }


    function happenChangeOfControl() public { // Assumed PartyB can call
        require(currentState == State.Active, "Agreement not in active state");
        require(msg.sender == address(this), "Not Party B"); // Placeholder.
        changeControl = true;
        changeControlDate = block.timestamp;
        emit ChangeOfControlHappened();
    }

    function notifyChangeOfControl() public { // Assumed PartyB can call
        require(currentState == State.Active, "Agreement not in active state");
        require(msg.sender == address(this), "Not Party B"); // Placeholder.
        require(block.timestamp <= changeControlDate + 1 days, "Notification period expired");
        notifyChangeControlDate = block.timestamp;
        emit ChangeOfControlNotified();
    }



    function notifyTerminationOnChangeControl() public {  // Assumed PartyA can call
        require(currentState == State.Active, "Agreement not in active state");
        require(msg.sender == address(this), "Not Party A"); // Placeholder for partyA address check.
        require(changeControl, "No change of control happened");
        notifyTerminationOfChangeDate = block.timestamp;     
        emit TerminationOnChangeControlNotified();
    }



    function terminateOnChangeControl() public { // Assumed PartyB can call
        require(currentState == State.Active, "Agreement not in active state");
        require(msg.sender == address(this), "Not Party B"); // Placeholder.
        require(block.timestamp > notifyTerminationOfChangeDate + changeInControlPeriod, "Termination period not reached");
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit StateChanged(State.Terminated);

    }



    function terminateNotification() public {
        require(currentState == State.Active, "Agreement not in active state");
        terminationNoticeDate = block.timestamp;
        emit TerminationNotification();
    }


    function terminateAgreement() public {
        require(currentState == State.Active, "Agreement not in active state");
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination period not reached");

        patentOwnership = partyA.name;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit StateChanged(State.Terminated);

    }

}
pragma solidity ^0.8.0;

contract Agreement {

    struct Party {
        string name;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    uint256 public executionDate;
    uint256 public annualMeeting2025;
    uint256 public cooperationPeriod;
    bool public materialBreach;
    uint256 public materialBreachNoticeDate;
    uint256 public materialBreachRemedyDeadline;
    bool public nonDisparagementActive;
    uint256 public terminationDate;
    bool public isTerminated;
    string public governingLaw;

    enum State { Draft, Active, Violated, Terminated }
    State public currentState;

    event StateChanged(State newState);
    event SignAgreement(address actor);
    event BreachNonDisparagement(address actor, bool disparagingStatement);
    event RemedyMaterialBreach(address actor);
    event MaterialBreachUnremedied();
    event TerminateAgreement(address actor);


    constructor() {
        partyA.name = "JANA Partners LLC";
        partyB.name = "URS Corporation";
        annualMeeting2025 = 1451520000; // "2015-12-31"
        governingLaw = "Delaware";
        nonDisparagementActive = true;
        currentState = State.Draft;
        emit StateChanged(State.Draft);
    }

    function signAgreement() external {
        require(currentState == State.Draft, "Invalid state");

        if (msg.sender == address(this)) {  // Placeholder for automated actor representation.  In real use, replace with wallet address or similar. 
            partyA.signed = true;
        }
        else if (msg.sender == address(0x1)) { // Placeholder, replace with a real address
            partyB.signed = true;
        }
        emit SignAgreement(msg.sender);


        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            cooperationPeriod = executionDate + annualMeeting2025 - 30 days;
            currentState = State.Active;
            emit StateChanged(State.Active);
        }
    }

    function breachNonDisparagement(bool disparagingStatement) external {
        require(currentState == State.Active, "Invalid state");
        require(nonDisparagementActive && disparagingStatement, "Conditions not met");

        materialBreach = true;
        materialBreachNoticeDate = block.timestamp;
        materialBreachRemedyDeadline = block.timestamp + 3 days; // Placeholder for 3 business days calculation
        emit BreachNonDisparagement(msg.sender, disparagingStatement);
    }

    function remedyMaterialBreach() external {
        require(currentState == State.Active, "Invalid state");
        require(block.timestamp <= materialBreachRemedyDeadline, "Remedy deadline passed");

        materialBreach = false;
        emit RemedyMaterialBreach(msg.sender);
    }

    function materialBreachUnremedied() external {
        require(currentState == State.Active, "Invalid state");
        require(block.timestamp > materialBreachRemedyDeadline && materialBreach, "Conditions not met");

        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        currentState = State.Violated;
        emit StateChanged(State.Violated);
        emit MaterialBreachUnremedied();

    }

    function terminateAgreement() external {
        require(currentState == State.Active, "Invalid state");
        require(block.timestamp < cooperationPeriod && !materialBreach, "Conditions not met");

        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        currentState = State.Terminated;
        emit StateChanged(State.Terminated);
        emit TerminateAgreement(msg.sender);
    }
}
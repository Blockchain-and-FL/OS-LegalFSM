pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, violated, terminated }
    State public currentState;

    address public partyA;
    address public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint public executionDate;
    uint public annualMeeting2025;
    uint public cooperationPeriod;
    bool public materialBreach;
    uint public materialBreachNoticeDate;
    uint public materialBreachRemedyDeadline;
    bool public nonDisparagementActive;
    uint public terminationDate;
    bool public isTerminated;
    string public governingLaw;

    constructor() {
        partyAName = "JANA Partners LLC";
        partyBName = "URS Corporation";
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        annualMeeting2025 = uint(keccak256(abi.encodePacked("2015-12-31"))) * 1 seconds;
        cooperationPeriod = 0;
        materialBreach = false;
        materialBreachNoticeDate = 0;
        materialBreachRemedyDeadline = 0;
        nonDisparagementActive = true;
        terminationDate = 0;
        isTerminated = false;
        governingLaw = "Delaware";
        currentState = State.draft;
    }

    event sign_agreement();
    event breach_non_disparagement();
    event remedy_material_breach();
    event material_breach_unremedied();
    event terminate_agreement();
    event StateTransition(State from, State to);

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
            cooperationPeriod = executionDate + annualMeeting2025 - 30 days;
        }
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
        currentState = State.active;
    }

    function breachNonDisparagement(bool disparagingStatement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(nonDisparagementActive, "Non-disparagement is not active.");
        require(disparagingStatement, "Disparaging statement is false.");
        materialBreach = true;
        materialBreachNoticeDate = block.timestamp;
        emit breach_non_disparagement();
    }

    function remedyMaterialBreach() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= materialBreachNoticeDate + 3 days, "Remedy deadline passed.");
        materialBreach = false;
        emit remedy_material_breach();
    }

    function materialBreachUnremedied() public {
        require(currentState == State.active, "Invalid state transition.");
        require(materialBreach, "Material breach is not true.");
        require(block.timestamp > materialBreachRemedyDeadline, "Remedy deadline not reached.");
        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        emit material_breach_unremedied();
        emit StateTransition(State.active, State.violated);
        currentState = State.violated;
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < cooperationPeriod, "Cooperation period ended.");
        require(!materialBreach, "Material breach is true.");
        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
        currentState = State.terminated;
    }
}

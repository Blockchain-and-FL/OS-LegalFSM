pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, violated, terminated }
    State public currentState;
    address public partyA;
    address public partyB;
    mapping (address => bool) public signatures;
    uint public executionDate;
    uint public cooperationPeriod;
    bool public materialBreach;
    uint public materialBreachNoticeDate;
    uint public materialBreachRemedyDeadline;
    bool public nonDisparagementActive;
    uint public terminationDate;
    bool public isTerminated;
    string public governingLaw;

    constructor() {
        partyA = payable(address(uint160(uint256(keccak256(abi.encodePacked("JANA Partners LLC"))))));
        partyB = payable(address(uint160(uint256(keccak256(abi.encodePacked("URS Corporation"))))));
        signatures[partyA] = false;
        signatures[partyB] = false;
        executionDate = 0;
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

    event sign_agreement(address actor);
    event breach_non_disparagement(address actor);
    event remedy_material_breach(address actor);
    event material_breach_unremedied(address actor);
    event terminate_agreement(address actor);
    event StateTransition(State from, State to);

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        signatures[msg.sender] == true;
        if (signatures[partyA] && signatures[partyB]) {
            executionDate = block.timestamp;
            cooperationPeriod = executionDate + uint256(keccak256(abi.encodePacked("2015-12-31"))) - 30 days;
            currentState = State.active;
            emit sign_agreement(msg.sender);
            emit StateTransition(State.draft, State.active);
        }
    }

    function breachNonDisparagement(bool disparagingStatement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(nonDisparagementActive, "Non-disparagement is not active.");
        require(disparagingStatement, "Disparaging statement is false.");
        materialBreach = true;
        materialBreachNoticeDate = block.timestamp;
        emit breach_non_disparagement(msg.sender);
    }

    function remedyMaterialBreach() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= materialBreachNoticeDate + 3 days, "Remedy deadline passed.");
        materialBreach = false;
        emit remedy_material_breach(msg.sender);
    }

    function materialBreachUnremedied() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > materialBreachRemedyDeadline, "Remedy deadline not passed.");
        require(materialBreach, "Material breach is not true.");
        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        currentState = State.violated;
        emit material_breach_unremedied(msg.sender);
        emit StateTransition(State.active, State.violated);
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < cooperationPeriod, "Cooperation period ended.");
        require(!materialBreach, "Material breach is true.");
        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        currentState = State.terminated;
        emit terminate_agreement(msg.sender);
        emit StateTransition(State.active, State.terminated);
    }
}

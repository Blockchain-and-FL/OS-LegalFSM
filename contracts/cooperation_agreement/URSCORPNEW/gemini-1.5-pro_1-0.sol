pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, violated, terminated }
    State public currentState;

    address payable public partyA;
    address payable public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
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


    // Events for state transitions
    event StateTransition(State from, State to);
    event sign_agreement();
    event breach_non_disparagement();
    event remedy_material_breach();
    event material_breach_unremedied();
    event terminate_agreement();


    constructor() {
        partyAName = "JANA Partners LLC";
        partyBName = "URS Corporation";
        annualMeeting2025 = 1451520000; //2015-12-31
        governingLaw = "Delaware";
        nonDisparagementActive = true;
        currentState = State.draft;  // Initial state
    }



    function setParties(address payable _partyA, address payable _partyB) public {
        require(currentState == State.draft, "Agreement must be in draft state.");  // Additional check
        partyA = _partyA;
        partyB = _partyB;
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
            cooperationPeriod = executionDate + annualMeeting2025 - 30 days;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }


    function breachNonDisparagement(bool disparagingStatement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(nonDisparagementActive && disparagingStatement, "Conditions not met.");

        materialBreach = true;
        materialBreachNoticeDate = block.timestamp;
        materialBreachRemedyDeadline = block.timestamp + 3 days; //Simplified business days calculation.
        emit breach_non_disparagement();


    }

    function remedyMaterialBreach() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= materialBreachNoticeDate + 3 days, "Remedy deadline passed."); // Simplified business days

        materialBreach = false;
        emit remedy_material_breach();

    }

    function materialBreachUnremedied() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > materialBreachRemedyDeadline && materialBreach, "Conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        currentState = State.violated;
        emit material_breach_unremedied();
        emit StateTransition(State.active, State.violated);


    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < cooperationPeriod && !materialBreach, "Conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }


      // Helper function to ensure safe transfers 
    function safeTransfer(address payable _to, uint256 _amount) internal {  // Internal helper function
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}
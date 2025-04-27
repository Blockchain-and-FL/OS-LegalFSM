pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { Draft, Active, Violated, Terminated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA = Party("JANA Partners LLC", 0x1234567890123456789012345678901234567890, false);
    Party public partyB = Party("URS Corporation", 0x0987654321098765432109876543210987654321, false);

    uint256 public executionDate;
    uint256 public annualMeeting2025 = 1672444800; // 2015-12-31 in epoch time
    uint256 public cooperationPeriod;
    bool public materialBreach = false;
    uint256 public materialBreachNoticeDate;
    uint256 public materialBreachRemedyDeadline;
    bool public nonDisparagementActive = true;
    uint256 public terminationDate;
    bool public isTerminated = false;
    string public governingLaw = "Delaware";

    event SignAgreement();
    event StateTransition(State from, State to);
    event BreachNonDisparagement();
    event RemedyMaterialBreach();
    event MaterialBreachUnremedied();
    event TerminateAgreement();

    modifier onlyEitherParty {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public onlyEitherParty {
        require(currentState == State.Draft, "Invalid state transition.");
        
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            cooperationPeriod = executionDate + (annualMeeting2025 - 30 days);
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        
        emit SignAgreement();
    }

    function breachNonDisparagement(bool disparagingStatement) public onlyEitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(nonDisparagementActive && disparagingStatement, "Conditions not met.");
        
        materialBreach = true;
        materialBreachNoticeDate = block.timestamp;
        
        emit BreachNonDisparagement();
    }
    
    function remedyMaterialBreach() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= materialBreachNoticeDate + 3 days, "Remedy period expired.");

        materialBreach = false;
        
        emit RemedyMaterialBreach();
    }
    
    function materialBreachUnremedied() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > materialBreachRemedyDeadline && materialBreach, "Invalid conditions.");
        
        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        currentState = State.Violated;
        
        emit MaterialBreachUnremedied();
        emit StateTransition(State.Active, State.Violated);
    }
    
    function terminateAgreement() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < cooperationPeriod && !materialBreach, "Conditions to terminate not met.");
        
        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        currentState = State.Terminated;
        
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }
}
pragma solidity ^0.8.0;

contract FSMContract {

    // Enumeration of states
    enum State { draft, active, terminated }
    State public currentState;

    // Party data structures
    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    address public regulatoryAgency;

    // Contract data
    uint256 public executionDate;
    uint256 public effectivePeriod;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public isManagementActive;
    string[] public auditRecords;
    string public violationDetails;
    uint256 public violationDate;
    bool public isRenewed;
    uint256 public renewPeriod;

    // Events
    event sign_agreement();
    event management_terminated();
    event notify_termination();
    event terminate_agreement();
    event request_audit();
    event report_error(string errorDetails);
    event StateTransition(State from, State to);

    // Initial setup in constructor
    constructor(address _partyAWallet, address _partyBWallet, address _regulatoryAgency) {
        partyA = Party("Trust", _partyAWallet, false);
        partyB = Party("Adviser", _partyBWallet, false);
        regulatoryAgency = _regulatoryAgency;
        executionDate = 1592956800;  // "2020-06-24" in Unix timestamp
        effectivePeriod = 2 * 365 days;
        terminationNoticePeriod = 60 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        isTerminated = false;
        isManagementActive = true;
        violationDate = 0;
        isRenewed = false;
        renewPeriod = 0;
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        }
        if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            uint256 endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit sign_agreement();
            emit StateTransition(State.draft, State.active);
        }
    }
    
    function managementTerminated() public {
        require(currentState == State.active, "Invalid state transition.");
        require(!isManagementActive, "Management is still active.");
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit management_terminated();
        emit StateTransition(State.active, State.terminated);
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < executionDate + effectivePeriod - terminationNoticePeriod, "Too late for notice.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not given.");
        require(block.timestamp < executionDate + effectivePeriod, "Agreement already ended.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function requestAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == regulatoryAgency, "Unauthorized entity.");
        // Grant access logic not applicable in Ethereum, emitting event instead
        emit request_audit();
    }

    function reportError(string memory errorDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        auditRecords.push(errorDetails);
        emit report_error(errorDetails);
    }
}
pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated }
    State public currentState;

    address public partyA;
    address public partyB;
    address public regulatoryAgency;

    bool public partyASigned;
    bool public partyBSigned;

    bool public isManagementActive;
    bool public isTerminated;
    bool public isRenewed;

    uint public executionDate;
    uint public effectivePeriod;
    uint public terminationNoticePeriod;

    uint public endDate;
    uint public terminationDate;
    uint public terminationNoticeDate;

    string public violationDetails;

    struct AuditRecord {
        string details;
        uint date;
    }
    AuditRecord[] public auditRecords;

    constructor() {
        currentState = State.draft;
        isManagementActive = true;
        isTerminated = false;
        isRenewed = false;
        executionDate = 1592966400; // 2020-06-24
        effectivePeriod = 730 days; // 2 years
        terminationNoticePeriod = 60 days;
        endDate = executionDate + effectivePeriod;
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
            endDate = executionDate + effectivePeriod;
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
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Termination notice period has passed.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0 && block.timestamp < endDate, "Invalid termination.");
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function requestAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == regulatoryAgency, "Unauthorized party.");
        // grant access to auditRecords for current actor
        emit request_audit();
    }

    function reportError(string memory errorDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        auditRecords.push(AuditRecord(errorDetails, block.timestamp));
        emit report_error();
    }

    event sign_agreement();
    event management_terminated();
    event notify_termination();
    event terminate_agreement();
    event request_audit();
    event report_error();
    event StateTransition(State from, State to);
}

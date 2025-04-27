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

    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public endDate;

    string public violationDetails;
    uint public violationDate;

    uint[] public auditRecords;

    constructor() {
        partyA = payable(address(0x5B38Da6a701c568545dCfcB03FcB875f56beddC4));
        partyB = payable(address(0x5B38Da6a701c568545dCfcB03FcB875f56beddC4));
        regulatoryAgency = address(0);
        executionDate = 1592966400; // 2020-06-24
        effectivePeriod = 2 * 365 days;
        terminationNoticePeriod = 60 days;
        isManagementActive = true;
        isTerminated = false;
        isRenewed = false;
        currentState = State.draft;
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
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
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
        require(terminationNoticeDate != 0 && block.timestamp < endDate, "Termination conditions not met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function requestAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == regulatoryAgency, "Unauthorized party.");
        // Grant access to auditRecords for current actor
        emit request_audit();
    }

    function reportError(string memory errorDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        // Record errorDetails for audit
        emit report_error(errorDetails);
    }

    event sign_agreement();
    event management_terminated();
    event notify_termination();
    event terminate_agreement();
    event request_audit();
    event report_error(string);
    event StateTransition(State, State);
}

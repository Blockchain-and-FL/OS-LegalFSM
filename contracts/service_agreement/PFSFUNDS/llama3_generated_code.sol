pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated }
    State public currentState;

    address public partyA;
    address public partyB;
    address public regulatoryAgency;

    bool public partyASigned;
    bool public partyBSigned;

    uint public executionDate;
    uint public effectivePeriod;
    uint public terminationNoticePeriod;

    uint public terminationNoticeDate;
    uint public terminationDate;

    bool public isTerminated;
    bool public isManagementActive;

    string public violationDetails;
    uint public violationDate;

    bool public isRenewed;
    uint public renewPeriod;

    uint[] public auditRecords;

    event sign_agreement(address indexed actor);
    event management_terminated();
    event notify_termination();
    event terminate_agreement();
    event request_audit(address indexed actor);
    event report_error(string errorDetails);
    event StateTransition(State from, State to);

    constructor() {
        partyA = payable(address(uint160(uint256(keccak256(abi.encodePacked("Trust"))))));
        partyB = payable(address(uint160(uint256(keccak256(abi.encodePacked("Adviser"))))));
        regulatoryAgency = address(0);
        executionDate = 1592966400; // 2020-06-24
        effectivePeriod = 2 * 365 days;
        terminationNoticePeriod = 60 days;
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
            executionDate + effectivePeriod;
        }
        currentState = State.active;
        emit sign_agreement(msg.sender);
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
        require(block.timestamp <= executionDate + effectivePeriod - terminationNoticePeriod, "Termination notice period has passed.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0 && block.timestamp <= executionDate + effectivePeriod, "Termination notice date is not set or termination date has passed.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function requestAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == regulatoryAgency, "Unauthorized party.");
        // grant access to auditRecords for current actor
        emit request_audit(msg.sender);
    }

    function reportError(string memory errorDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        violationDetails = errorDetails;
        // record errorDetails for audit
        emit report_error(errorDetails);
    }
}

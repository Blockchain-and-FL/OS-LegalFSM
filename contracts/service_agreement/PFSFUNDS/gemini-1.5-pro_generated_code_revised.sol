pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated }

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    struct AuditRecord {
        address actor;
        uint256 timestamp;
        string details;
    }
    Party public partyA;
    Party public partyB;
    address public regulatoryAgency;
    uint256 public executionDate;
    uint256 public effectivePeriod;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public isManagementActive;
    AuditRecord[] public auditRecords;
    string public violationDetails;
    uint256 public violationDate;
    bool public isRenewed;
    uint256 public renewPeriod;
    uint256 public endDate;

    State public currentState;

    event sign_agreement();
    event management_terminated();
    event notify_termination();
    event terminate_agreement();
    event request_audit();
    event report_error(string errorDetails);
    event StateTransition(State from, State to);


    constructor(address _partyA, address _partyB, uint256 _executionDate, uint256 _effectivePeriod, address payable _regulatoryAgency) {
        partyA.name = "Trust";
        partyB.name = "Adviser";
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
        regulatoryAgency=_regulatoryAgency;
        executionDate = _executionDate;
        effectivePeriod = _effectivePeriod;
        terminationNoticePeriod = 60 days;
        isManagementActive = true;
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }

        emit sign_agreement();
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
        require(block.timestamp <= endDate - terminationNoticePeriod, "Too late for termination notice.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not given.");
        require(block.timestamp <= endDate, "Agreement already ended.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function requestAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == regulatoryAgency, "Unauthorized party.");

        // In a real-world scenario, access control logic would be implemented here.
        // For this example, we simply emit an event.
        emit request_audit();
    }

    function reportError(string memory errorDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        auditRecords.push(AuditRecord(msg.sender, block.timestamp, errorDetails));
        emit report_error(errorDetails);
    }


    function safeTransfer(address payable _to, uint256 _amount) internal {  // Placeholder - DO NOT use in production without reentrancy guard
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

}
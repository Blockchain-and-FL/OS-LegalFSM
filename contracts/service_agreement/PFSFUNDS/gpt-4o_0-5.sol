// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {
    enum State { Draft, Active, Terminated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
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
    string[] public auditRecords;
    string public violationDetails;
    uint256 public violationDate;
    bool public isRenewed;
    uint256 public renewPeriod;
    uint256 public endDate;

    event SignAgreement();
    event ManagementTerminated();
    event NotifyTermination();
    event TerminateAgreement();
    event RequestAudit(address requester);
    event ReportError(string errorDetails);
    event StateTransition(State from, State to);

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor(address _partyA, address _partyB, address _regulatoryAgency) {
        partyA = Party("Trust", _partyA, false);
        partyB = Party("Adviser", _partyB, false);
        regulatoryAgency = _regulatoryAgency;
        executionDate = 1592956800; // 2020-06-24
        effectivePeriod = 2 * 365 days;
        terminationNoticePeriod = 60 days;
        isManagementActive = true;
        currentState = State.Draft;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        }
        if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit SignAgreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function managementTerminated() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(!isManagementActive, "Management is still active.");
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit ManagementTerminated();
        emit StateTransition(State.Active, State.Terminated);
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Termination notice period has passed.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not given.");
        require(block.timestamp < endDate, "End date has passed.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function requestAudit() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == regulatoryAgency, "Unauthorized requester.");
        // Grant access to audit records for the current actor
        emit RequestAudit(msg.sender);
    }

    function reportError(string memory errorDetails) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        auditRecords.push(errorDetails);
        emit ReportError(errorDetails);
    }
}
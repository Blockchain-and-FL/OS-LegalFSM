// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMAgreement {
    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    enum State { Draft, Active, Terminated }
    State public currentState;

    Party public partyA;
    Party public partyB;
    address public regulatoryAgency;

    uint public executionDate;
    uint public effectivePeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    bool public isManagementActive;
    string[] public auditRecords;
    string public violationDetails;
    uint public violationDate;
    bool public isRenewed;
    uint public renewPeriod;
    
    uint public endDate;

    event SignAgreement();
    event ManagementTerminated();
    event NotifyTermination();
    event TerminateAgreement();
    event RequestAudit();
    event ReportError(string errorDetails);
    event StateTransition(State from, State to);
    event TerminationNoticeDateRecorded(uint noticeDate);

    constructor(address _partyA, address _partyB) {
        partyA = Party("Trust", _partyA, false);
        partyB = Party("Adviser", _partyB, false);
        regulatoryAgency = address(0);
        executionDate = 1592956800; // 2020-06-24
        effectivePeriod = 730 days; // 2 * 365 days
        terminationNoticePeriod = 60 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        isTerminated = false;
        isManagementActive = true;
        currentState = State.Draft;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    function signAgreement() public onlyEitherParty {
        require(currentState == State.Draft, "Invalid state transition.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            currentState = State.Active;
            endDate = executionDate + effectivePeriod;
            emit StateTransition(State.Draft, State.Active);
        }

        emit SignAgreement();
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

    function notifyTermination() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Past termination notice period");

        terminationNoticeDate = block.timestamp;

        emit NotifyTermination();
        emit TerminationNoticeDateRecorded(terminationNoticeDate);
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not given.");
        require(block.timestamp <= endDate, "Past contract end date.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;

        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function requestAudit() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == regulatoryAgency, "Unauthorized actor.");

        emit RequestAudit();
    }

    function reportError(string memory errorDetails) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized actor.");
        
        auditRecords.push(errorDetails);

        emit ReportError(errorDetails);
    }

    receive() external payable { }
}

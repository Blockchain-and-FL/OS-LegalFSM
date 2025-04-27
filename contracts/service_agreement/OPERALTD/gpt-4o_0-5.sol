// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    address public RBI;
    uint256 public serviceStart;
    uint256 public serviceEnd;
    uint256 public effectivePeriod;
    bool public isTerminated;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isRenewed;
    bool public dataProtectionComplied;
    string[] public violations;
    uint256 public totalLiability;
    uint256 public maxLiability;
    bool public rbiAuditStatus;

    event SignAgreement();
    event StateTransition(State from, State to);
    event ContractRenewalCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event DataProtectionCheck();
    event RequestRBIAudit();
    event DataLossDetected();
    event LiabilityClaim();
    event IPInfringementDetected();

    constructor() {
        partyA = Party("PC Financial Services Private Limited", msg.sender, false);
        partyB = Party("Mobimagic Co., Ltd.", address(0), false);
        serviceStart = 1554076800; // 2019-04-01
        serviceEnd = 1585526400; // 2020-03-30
        effectivePeriod = 365 days;
        isTerminated = false;
        terminationNoticePeriod = 30 days;
        isRenewed = false;
        dataProtectionComplied = true;
        totalLiability = 0;
        maxLiability = 10000;
        rbiAuditStatus = false;
        currentState = State.Draft;
    }

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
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
            emit SignAgreement();
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > serviceEnd && !isTerminated, "Contract cannot be renewed.");
        isRenewed = true;
        serviceEnd += effectivePeriod;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < serviceEnd - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < serviceEnd && terminationNoticeDate != 0, "Cannot terminate contract.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function dataProtectionCheck() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(!dataProtectionComplied, "Data protection complied.");
        violations.push("Data protection non-compliance");
        currentState = State.Violated;
        emit DataProtectionCheck();
        emit StateTransition(State.Active, State.Violated);
    }

    function requestRbiAudit() public {
        require(msg.sender == RBI, "Unauthorized party.");
        require(currentState == State.Active, "Invalid state transition.");
        // Grant access to records for RBI (implementation depends on context)
        rbiAuditStatus = true;
        emit RequestRBIAudit();
    }

    function dataLossDetected(bool dataLoss) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(dataLoss, "No data loss detected.");
        violations.push("Data retention issue");
        currentState = State.Violated;
        emit DataLossDetected();
        emit StateTransition(State.Active, State.Violated);
    }

    function liabilityClaim(uint256 _totalLiability) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(_totalLiability > maxLiability, "Liability does not exceed maximum.");
        violations.push("Accumulated loss more than maximum liability");
        currentState = State.Violated;
        emit LiabilityClaim();
        emit StateTransition(State.Active, State.Violated);
    }

    function ipInfringementDetected() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        violations.push("IP infringement");
        if (block.timestamp > serviceEnd) {
            isTerminated = true;
        }
        currentState = State.Violated;
        emit IPInfringementDetected();
        emit StateTransition(State.Active, State.Violated);
    }
}
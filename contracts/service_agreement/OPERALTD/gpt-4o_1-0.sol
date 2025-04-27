// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractLifecycle {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA = Party("PC Financial Services Private Limited", address(0), false);
    Party public partyB = Party("Mobimagic Co., Ltd.", address(0), false);

    address public RBI = address(0);
    uint public serviceStart = 1554076800; // 2019-04-01
    uint public serviceEnd = 1585526400; // 2020-03-30
    uint public effectivePeriod = 365 days;
    bool public isTerminated = false;
    uint public terminationNoticePeriod = 30 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isRenewed = false;
    bool public dataProtectionComplied = true;
    string[] public violations;
    uint public totalLiability = 0;
    uint public maxLiability = 10000;
    bool public rbiAuditStatus = false;

    event StateTransition(State from, State to);
    event SignAgreement(address indexed actor);
    event ContractRenewalCheck();
    event NotifyTermination(address indexed actor);
    event TerminateAgreement();
    event DataProtectionCheck(address indexed actor);
    event RequestRBIAudit();
    event DataLossDetected(address indexed actor, bool dataLoss);
    event LiabilityClaim(address indexed actor, uint totalLiability);
    event IPInfringementDetected(address indexed actor);
    event Terminated();
    event Violated();

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            emit SignAgreement(msg.sender);
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > serviceEnd && !isTerminated, "Cannot renew the contract.");

        isRenewed = true;
        serviceEnd += effectivePeriod;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < serviceEnd - terminationNoticePeriod, "Termination notice period has passed.");

        terminationNoticeDate = block.timestamp;
        emit NotifyTermination(msg.sender);
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < serviceEnd && terminationNoticeDate != 0, "Termination conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
        emit Terminated();
    }

    function dataProtectionCheck() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(!dataProtectionComplied, "Data protection is compliant.");

        violations.push("Data protection non-compliance");
        // Update totalLiability if there are any penalties
        currentState = State.Violated;
        emit DataProtectionCheck(msg.sender);
        emit StateTransition(State.Active, State.Violated);
        emit Violated();
    }

    function requestRBIAudit() public {
        require(msg.sender == RBI, "Unauthorized party.");
        require(currentState == State.Active, "Invalid state transition.");

        // Grant access to records for RBI
        rbiAuditStatus = true;
        emit RequestRBIAudit();
    }

    function dataLossDetected(bool dataLoss) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(dataLoss, "Data loss not detected.");

        violations.push("Data retention issue");
        currentState = State.Violated;
        emit DataLossDetected(msg.sender, dataLoss);
        emit StateTransition(State.Active, State.Violated);
        emit Violated();
    }

    function liabilityClaim(uint claimAmount) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(claimAmount > maxLiability, "Claim does not exceed maximum liability.");

        violations.push("Accumulated loss more than maximum liability");
        currentState = State.Violated;
        emit LiabilityClaim(msg.sender, claimAmount);
        emit StateTransition(State.Active, State.Violated);
        emit Violated();
    }

    function ipInfringementDetected() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");

        violations.push("IP infringement");
        if (block.timestamp > serviceEnd) {
            isTerminated = true;
        }
        currentState = State.Violated;
        emit IPInfringementDetected(msg.sender);
        emit StateTransition(State.Active, State.Violated);
        emit Violated();
    }

    // Additional helper functions for setting the wallet addresses
    function setPartyAWallet(address _wallet) public {
        require(partyA.wallet == address(0), "Party A wallet already set.");
        partyA.wallet = _wallet;
    }

    function setPartyBWallet(address _wallet) public {
        require(partyB.wallet == address(0), "Party B wallet already set.");
        partyB.wallet = _wallet;
    }

    function setRBIAddress(address _rbi) public {
        require(RBI == address(0), "RBI address already set.");
        RBI = _rbi;
    }
}
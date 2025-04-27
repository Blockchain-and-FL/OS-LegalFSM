// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractManagement {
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

    event SignAgreement();
    event ContractRenewalCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event DataProtectionCheck();
    event RequestRbiAudit();
    event DataLossDetected();
    event LiabilityClaim();
    event IpInfringementDetected();
    event StateTransition(State from, State to);
    
    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, 
                "Unauthorized party.");
        _;
    }
    
    modifier onlyRBI() {
        require(msg.sender == RBI, "Unauthorized entity.");
        _;
    }
    
    constructor(address _partyAWallet, address _partyBWallet, address _RBI) {
        partyA = Party("PC Financial Services Private Limited", _partyAWallet, false);
        partyB = Party("Mobimagic Co., Ltd.", _partyBWallet, false);
        RBI = _RBI;
        currentState = State.Draft;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Agreement signing not allowed.");
        
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        } 

        if (partyA.signed && partyB.signed) {
            currentState = State.Active;
            emit SignAgreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > serviceEnd, "Service end not reached.");
        require(!isTerminated, "Contract is terminated.");
        
        isRenewed = true;
        serviceEnd += effectivePeriod;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= serviceEnd - terminationNoticePeriod, 
                "Termination notice period passed.");
        
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= serviceEnd, "Service period already ended.");
        require(terminationNoticeDate != 0, "Termination notice not recorded.");
        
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
        // Example penalty can be hard-coded or set dynamically - for now we assume some value for demonstration
        totalLiability += 500; // Hypothetical penalty amount
        currentState = State.Violated;
        emit DataProtectionCheck();
        emit StateTransition(State.Active, State.Violated);
    }

    function requestRbiAudit() public onlyRBI {
        require(currentState == State.Active, "Invalid state transition.");
        
        rbiAuditStatus = true;
        emit RequestRbiAudit();
    }

    function dataLossDetected(bool dataLoss) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(dataLoss, "Data loss not detected.");
        
        violations.push("Data retention issue");
        emit DataLossDetected();
    }

    function liabilityClaim(uint _totalLiability) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(_totalLiability > maxLiability, 
                "Liability does not exceed maximum limit.");
        
        totalLiability = _totalLiability;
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
        emit IpInfringementDetected();
        emit StateTransition(State.Active, State.Violated);
    }
}
pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    address private RBI;
    uint private serviceStart;
    uint private serviceEnd;
    uint private effectivePeriod;
    bool private isTerminated;
    uint private terminationNoticePeriod;
    uint private terminationNoticeDate;
    uint private terminationDate;
    bool private isRenewed;
    bool private dataProtectionComplied;
    string[] private violations;
    uint private totalLiability;
    uint private maxLiability;
    bool private rbiAuditStatus;

    // Events
    event SignAgreement(address indexed actor);
    event ContractRenewalCheck();
    event NotifyTermination(address indexed actor);
    event TerminateAgreement();
    event DataProtectionCheck(address indexed actor);
    event RequestRBIAudit();
    event DataLossDetected(address indexed actor);
    event LiabilityClaim(address indexed actor);
    event IpInfringementDetected(address indexed actor);

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only party A can perform this action");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only party B can perform this action");
        _;
    }

    modifier onlyRBI() {
        require(msg.sender == RBI, "Only RBI can perform this action");
        _;
    }

    // Constructor
    constructor() {
        partyA = address("PC Financial Services Private Limited");
        partyB = address("Mobimagic Co., Ltd.");
        serviceStart = 1554076800; // 2019-04-01
        serviceEnd = 1585593600; // 2020-03-30
        effectivePeriod = 365 days;
        terminationNoticePeriod = 30 days;
        maxLiability = 10000;
        dataProtectionComplied = true;
    }

    // FSM transitions
    function signAgreement() public {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            uint signDate = block.timestamp;
            emit SignAgreement(msg.sender);
        }
    }

    function contractRenewalCheck() public {
        require(block.timestamp > serviceEnd && !isTerminated, "Contract renewal check failed");
        isRenewed = true;
        serviceEnd += effectivePeriod;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public {
        require(block.timestamp < serviceEnd - terminationNoticePeriod && !isTerminated, "Termination notice failed");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination(msg.sender);
    }

    function terminateAgreement() public {
        require(block.timestamp < serviceEnd && terminationNoticeDate != 0, "Termination failed");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit TerminateAgreement();
    }

    function dataProtectionCheck() public {
        require(!dataProtectionComplied, "Data protection compliance failed");
        violations.push("Data protection non-compliance");
        totalLiability += 100; // applicable penalties
        emit DataProtectionCheck(msg.sender);
    }

    function requestRBIAudit() public onlyRBI {
        rbiAuditStatus = true;
        emit RequestRBIAudit();
    }

    function dataLossDetected(bool dataLoss) public onlyPartyB {
        require(dataLoss, "Data loss detection failed");
        violations.push("Data retention issue");
        emit DataLossDetected(msg.sender);
    }

    function liabilityClaim(uint totalLiability) public {
        require(totalLiability > maxLiability, "Liability claim failed");
        violations.push("accumulated loss more than maximum liability");
        emit LiabilityClaim(msg.sender);
    }

    function ipInfringementDetected() public {
        violations.push("IP infringement");
        if (block.timestamp > serviceEnd) {
            isTerminated = true;
        }
        emit IpInfringementDetected(msg.sender);
    }
}

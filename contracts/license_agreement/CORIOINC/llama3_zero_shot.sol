pragma solidity ^0.8.0;

contract CommerceContract {
    // State variables
    address public partyA;
    address public partyB;
    bool public partyASigned;
    bool public partyBSigned;
    address public auditParty;
    uint public signDate;
    uint public executionDate;
    uint public effectivePeriod;
    bool public isRenewed;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    bool public sourceCodeHosted;
    bool public licenseStatus;
    bool public softwareModificationStatus;
    uint public annualFee;
    address public IPRights;
    address public developmentOwnership;
    bool[2] public developmentSupport; // [continuousByA, independentByB]
    uint public auditThreshold;
    bool public softwareInstalled;
    string public violationDetails;
    uint public violationDate;
    bool public remoteAccess;
    uint public auditResult;
    bool public transferStatus;
    mapping(address => bool) public customers;

    // Events
    event SignAgreement(address indexed party);
    event InstallSoftware();
    event GrantAccess(address indexed customer);
    event SourceCodeHosting();
    event EscrowTrigger();
    event UseSourceCode();
    event PayAnnualFee();
    event IpOwnershipTransfer();
    event ContractRenewalCheck();
    event TransferContract(address indexed transferParty);
    event AuditCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event UseIntellectualProperty();

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only party A can perform this action");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only party B can perform this action");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only either party can perform this action");
        _;
    }

    // Constructor
    constructor() {
        partyA = address("Commerce One");
        partyB = address("Corio");
        executionDate = 1572345600; // 1999-10-29
        effectivePeriod = 5 * 365 days;
        renewPeriod = 1 * 365 days;
        terminationNoticePeriod = 30 days;
        annualFee = 100000;
        IPRights = partyA;
        developmentOwnership = partyB;
        developmentSupport = [false, true]; // [continuousByA, independentByB]
        auditThreshold = 5;
    }

    // State transitions
    function signAgreement() public {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned && block.timestamp >= executionDate && block.timestamp <= executionDate + effectivePeriod) {
            signDate = block.timestamp;
            licenseStatus = true;
            softwareModificationStatus = true;
            emit SignAgreement(msg.sender);
        }
    }

    function installSoftware() public onlyPartyB {
        require(licenseStatus, "License status is not true");
        softwareInstalled = true;
        emit InstallSoftware();
    }

    function grantAccess(address customer, bool remoteAccess) public onlyPartyB {
        require(licenseStatus && remoteAccess, "License status is not true or remote access is not granted");
        customers[customer] = true;
        emit GrantAccess(customer);
    }

    function sourceCodeHosting() public onlyPartyA {
        require(block.timestamp >= executionDate + 60 days && !sourceCodeHosted, "Source code hosting conditions not met");
        sourceCodeHosted = true;
        emit SourceCodeHosting();
    }

    function escrowTrigger(string memory partyAStatus, string memory breachSeverity, bool secretAgreement, bool codeAccess) public onlyPartyA {
        require(partyAStatus == "bankrupt" && breachSeverity == "severe", "Escrow trigger conditions not met");
        codeAccess = true;
        secretAgreement = true;
        emit EscrowTrigger();
    }

    function useSourceCode(bool secretAgreement, string memory usageType) public onlyPartyB {
        require(secretAgreement, "Secret agreement is not true");
        if (usageType == "maintenance" || usageType == "support") {
            emit UseSourceCode();
        } else {
            revert("Unauthorized use of source code!");
        }
    }

    function payAnnualFee() public onlyPartyB {
        require(annualFee > 0, "Annual fee is not greater than 0");
        payable(partyA).transfer(annualFee);
        emit PayAnnualFee();
    }

    function ipOwnershipTransfer(bool[2] memory developmentSupport) public onlyEitherParty {
        if (developmentSupport[0]) {
            IPRights = partyA;
        } else if (developmentSupport[1]) {
            developmentOwnership = partyB;
        }
        emit IpOwnershipTransfer();
    }

    function contractRenewalCheck() public {
        if (block.timestamp >= executionDate + effectivePeriod && !isTerminated) {
            isRenewed = true;
            executionDate += renewPeriod;
            emit ContractRenewalCheck();
        }
    }

    function transferContract(bool controlChange, bool isCompetitor, bool isCompetitorApproval, address transferParty) public onlyEitherParty {
        require(controlChange, "Control change is not true");
        if (!isCompetitor || (isCompetitor && isCompetitorApproval)) {
            transferStatus = true;
            partyA = transferParty;
            emit TransferContract(transferParty);
        } else {
            revert("Cannot transfer to a competitor without written consent.");
        }
    }

    function auditCheck(string memory auditStatus, address auditParty, uint auditResult, uint auditThreshold, uint auditFee) public onlyEitherParty {
        require((block.timestamp >= executionDate + 3 years) && (auditParty != address(0)), "Audit check conditions not met");
        auditParty = address(auditParty);
        if (auditStatus == "completed") {
            if (auditResult > auditThreshold) {
                payable(auditParty).transfer(auditFee);
            }
        } else {
            revert("Audit not yet completed.");
        }
        emit AuditCheck();
    }

    function notifyTermination() public onlyEitherParty {
        if (block.timestamp <= executionDate + effectivePeriod - terminationNoticePeriod) {
            terminationNoticeDate = block.timestamp;
            emit NotifyTermination();
        }
    }

    function terminateAgreement() public onlyEitherParty {
        if (block.timestamp <= executionDate + effectivePeriod && terminationNoticeDate != 0) {
            terminationDate = block.timestamp;
            isTerminated = true;
            remoteAccess = false;
            emit TerminateAgreement();
        }
    }

    function useIntellectualProperty(bool IPUsageCheck) public onlyEitherParty {
        if (!IPUsageCheck) {
            violationDate = block.timestamp;
            violationDetails = "IP usage is out of contract scope.";
            emit UseIntellectualProperty();
        }
    }
}

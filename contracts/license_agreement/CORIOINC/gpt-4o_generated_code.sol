// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {

    enum State { draft, active, terminated, violated }
    State public currentState;

    address public partyA;
    address public partyB;
    string public partyA_name = "Commerce One";
    string public partyB_name = "Corio";
    bool public partyA_signed = false;
    bool public partyB_signed = false;
    address public auditParty;
    uint256 public signDate;
    uint256 public executionDate = 939945600; // 1999-10-29
    uint256 public effectivePeriod = 5 * 365 days;
    bool public isRenewed = false;
    uint256 public renewPeriod = 1 * 365 days;
    uint256 public terminationNoticePeriod = 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated = false;
    bool public sourceCodeHosted = false;
    bool public licenseStatus = false;
    bool public softwareModificationStatus = false;
    uint256 public annualFee = 100000;
    string public IPRights = partyA_name;
    string public developmentOwnership = partyB_name;
    bool[2] public developmentSupport = [false, true]; // ["continuousByA", "independentByB"]
    uint256 public auditThreshold = 5;
    bool public softwareInstalled = false;
    string public violationDetails;
    uint256 public violationDate;
    bool public remoteAccess = false;
    uint256 public auditResult;
    bool public transferStatus = false;
    mapping(address => bool) public customers;

    event StateTransition(State from, State to);
    event SignAgreement();
    event InstallSoftware();
    event GrantAccess(address customer);
    event SourceCodeHosting();
    event EscrowTrigger();
    event UseSourceCode(string usageType);
    event PayAnnualFee(uint256 amount);
    event IPOwnershipTransfer();
    event ContractRenewal();
    event TransferContract();
    event AuditCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event UseIntellectualProperty();

    modifier onlyPartyAOrB() {
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        _;
    }

    modifier onlyPartyA() {
        require(msg.sender == partyA, "Unauthorized party.");
        _;
    }

    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        currentState = State.draft;
    }

    function signAgreement() external onlyPartyAOrB {
        require(currentState == State.draft, "Invalid state transition.");

        if (msg.sender == partyA) {
            partyA_signed = true;
        } else if (msg.sender == partyB) {
            partyB_signed = true;
        }

        if (partyA_signed && partyB_signed && block.timestamp <= executionDate + effectivePeriod) {
            signDate = block.timestamp;
            licenseStatus = true;
            softwareModificationStatus = true;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }

        emit SignAgreement();
    }

    function installSoftware() external {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(licenseStatus, "License status is false.");

        softwareInstalled = true;
        emit InstallSoftware();
    }

    function grantAccess(address customer) external {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(licenseStatus, "License status is false.");

        if (remoteAccess) {
            customers[customer] = true;
            emit GrantAccess(customer);
        } else {
            revert("Unauthorized access attempt!");
        }
    }

    function sourceCodeHosting() external onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > executionDate + 60 days, "Source code hosting time is not met.");
        require(!sourceCodeHosted, "Source code already hosted.");

        sourceCodeHosted = true;
        emit SourceCodeHosting();
    }

    function escrowTrigger(string memory partyAStatus, string memory breachSeverity, bool secretAgreement, bool codeAccess) external onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(keccak256(abi.encodePacked(partyAStatus)) == keccak256("bankrupt"), "PartyA status not bankrupt.");
        require(keccak256(abi.encodePacked(breachSeverity)) == keccak256("severe"), "Breach severity not severe.");

        codeAccess = true;
        secretAgreement = true;

        emit EscrowTrigger();
    }

    function useSourceCode(bool secretAgreement, string memory usageType) external {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(secretAgreement, "Secret agreement is not true.");

        if (
            keccak256(abi.encodePacked(usageType)) == keccak256("maintenance") || 
            keccak256(abi.encodePacked(usageType)) == keccak256("support")
        ) {
            emit UseSourceCode(usageType);
        } else {
            revert("Unauthorized use of source code!");
        }
    }

    function payAnnualFee(uint256 amount) external onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(amount > 0, "Annual fee must be greater than zero.");

        safeTransfer(payable(partyA), amount);
        emit PayAnnualFee(amount);
    }

    function ipOwnershipTransfer() external onlyPartyAOrB {
        require(currentState == State.active, "Invalid state transition.");

        if (developmentSupport[0]) {
            IPRights = partyA_name;
        }
        if (developmentSupport[1]) {
            developmentOwnership = partyB_name;
        }

        emit IPOwnershipTransfer();
    }

    function contractRenewalCheck() external {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > executionDate + effectivePeriod && !isTerminated, "Cannot renew.");

        isRenewed = true;
        executionDate += renewPeriod;
        emit ContractRenewal();
    }

    function transferContract(bool controlChange, bool isCompetitor, bool isCompetitorApproval, address transferParty) external onlyPartyAOrB {
        require(currentState == State.active, "Invalid state transition.");
        require(controlChange, "Control change is not true.");

        if (!isCompetitor || (isCompetitor && isCompetitorApproval)) {
            transferStatus = true;
            if (msg.sender == transferParty) {
                partyA = transferParty;
            } else {
                partyB = transferParty;
            }
            emit TransferContract();
        } else {
            revert("Cannot transfer to a competitor without written consent.");
        }
    }

    function auditCheck(uint256 auditStatus, address audit_Party, uint256 auditResult, uint256 auditFee) external onlyPartyAOrB {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > executionDate + 3 * 365 days, "Audit check time is not met.");
        require(audit_Party != address(0), "Audit party is null.");

        auditParty = audit_Party;

        if (auditStatus == 1) {
            if (auditResult > auditThreshold) {
                safeTransfer(payable(auditParty), auditFee);
            }
            emit AuditCheck();
        } else {
            revert("Audit not yet completed.");
        }
    }

    function notifyTermination() external onlyPartyAOrB {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= executionDate + effectivePeriod - terminationNoticePeriod, "Termination notice period passed.");
        
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() external {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= executionDate + effectivePeriod, "Cannot terminate after end date.");
        require(terminationNoticeDate != 0, "Termination notice not provided.");

        terminationDate = block.timestamp;
        isTerminated = true;
        remoteAccess = false;
        emit TerminateAgreement();

        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
    }

    function useIntellectualProperty(bool IP_UsageCheck) external onlyPartyAOrB {
        require(currentState == State.active, "Invalid state transition.");
        require(!IP_UsageCheck, "Intellectual property usage check is true.");

        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";

        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit UseIntellectualProperty();
    }

    function safeTransfer(address payable recipient, uint256 amount) internal {
        require(recipient != address(0), "Cannot transfer to zero address.");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }

    receive() external payable {}

    fallback() external payable {}
}
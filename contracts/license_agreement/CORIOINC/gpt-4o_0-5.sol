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

    Party public partyA = Party("Commerce One", msg.sender, false);
    Party public partyB = Party("Corio", address(0), false);

    address public auditParty;
    uint256 public signDate;
    uint256 public executionDate = 939340800; // 1999-10-29 in Unix timestamp
    uint256 public effectivePeriod = 5 * 365 days;
    uint256 public renewPeriod = 1 * 365 days;
    uint256 public terminationNoticePeriod = 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated = false;
    bool public sourceCodeHosted = false;
    bool public licenseStatus = false;
    bool public softwareModificationStatus = false;
    uint256 public annualFee = 100000;
    string public IPRights = partyA.name;
    string public developmentOwnership = partyB.name;
    bool[2] public developmentSupport = [false, true];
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
    event PayAnnualFee();
    event IPOwnershipTransfer();
    event ContractRenewalCheck();
    event TransferContract();
    event AuditCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event UseIntellectualProperty();

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Not authorized");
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

        if (partyA.signed && partyB.signed && block.timestamp <= executionDate + effectivePeriod) {
            signDate = block.timestamp;
            licenseStatus = true;
            softwareModificationStatus = true;
            currentState = State.Active;
            emit SignAgreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function installSoftware() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(licenseStatus, "License status is false.");
        softwareInstalled = true;
        emit InstallSoftware();
    }

    function grantAccess(address customer, bool remoteAccessInput) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(licenseStatus && remoteAccessInput, "Unauthorized access attempt!");
        customers[customer] = true;
        emit GrantAccess(customer);
    }

    function sourceCodeHosting() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp > executionDate + 60 days && !sourceCodeHosted, "Condition not met.");
        sourceCodeHosted = true;
        emit SourceCodeHosting();
    }

    function escrowTrigger(string memory partyAStatus, string memory breachSeverity, bool secretAgreement, bool codeAccess) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(keccak256(abi.encodePacked(partyAStatus)) == keccak256(abi.encodePacked("bankrupt")), "Condition not met.");
        require(keccak256(abi.encodePacked(breachSeverity)) == keccak256(abi.encodePacked("severe")), "Condition not met.");
        codeAccess = true;
        secretAgreement = true;
        emit EscrowTrigger();
    }

    function useSourceCode(bool secretAgreement, string memory usageType) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(secretAgreement, "Unauthorized use of source code!");
        if (keccak256(abi.encodePacked(usageType)) == keccak256(abi.encodePacked("maintenance")) || keccak256(abi.encodePacked(usageType)) == keccak256(abi.encodePacked("support"))) {
            emit UseSourceCode(usageType);
        } else {
            revert("Unauthorized use of source code!");
        }
    }

    function payAnnualFee(uint256 fee) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(fee > 0, "Annual fee must be greater than zero.");
        payable(partyA.wallet).transfer(fee);
        emit PayAnnualFee();
    }

    function ipOwnershipTransfer() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        if (developmentSupport[0]) {
            IPRights = partyA.name;
        }
        if (developmentSupport[1]) {
            developmentOwnership = partyB.name;
        }
        emit IPOwnershipTransfer();
    }

    function contractRenewalCheck(uint256 endDate) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated, "Condition not met.");
        isRenewed = true;
        endDate += renewPeriod;
        emit ContractRenewalCheck();
    }

    function transferContract(bool controlChange, bool isCompetitor, bool isCompetitorApproval, address transferParty) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(controlChange, "Control change must be true.");
        if (!isCompetitor || (isCompetitor && isCompetitorApproval)) {
            transferStatus = true;
            if (msg.sender == partyA.wallet) {
                partyA.wallet = transferParty;
            } else if (msg.sender == partyB.wallet) {
                partyB.wallet = transferParty;
            }
            emit TransferContract();
        } else {
            revert("Cannot transfer to a competitor without written consent.");
        }
    }

    function auditCheck(string memory auditStatus, address auditPartyInput, uint256 auditResultInput, uint256 auditThresholdInput, uint256 auditFee) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > executionDate + effectivePeriod + 3 * 365 days && auditParty != address(0), "Condition not met.");
        auditParty = auditPartyInput;
        if (keccak256(abi.encodePacked(auditStatus)) == keccak256(abi.encodePacked("completed"))) {
            if (auditResultInput > auditThresholdInput) {
                payable(auditParty).transfer(auditFee);
            }
        } else {
            revert("Audit not yet completed.");
        }
        emit AuditCheck();
    }

    function notifyTermination(uint256 endDate) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Condition not met.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement(uint256 endDate) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Condition not met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        remoteAccess = false;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function useIntellectualProperty(bool IPUsageCheck) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(!IPUsageCheck, "IP usage is within contract scope.");
        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        currentState = State.Violated;
        emit UseIntellectualProperty();
        emit StateTransition(State.Active, State.Violated);
    }
}
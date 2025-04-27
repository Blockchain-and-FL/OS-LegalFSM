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
    
    address public auditParty;
    uint256 public signDate;
    uint256 public executionDate = 972518400; // 1999-10-29
    uint256 public effectivePeriod = 5 * 365 days;
    bool public isRenewed;
    uint256 public renewPeriod = 1 * 365 days;
    uint256 public terminationNoticePeriod = 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public sourceCodeHosted;
    bool public licenseStatus;
    bool public softwareModificationStatus;
    uint256 public annualFee = 100000;
    string public IPRights;
    string public developmentOwnership;
    bool[2] public developmentSupport = [false, true]; // continuousByA, independentByB
    uint256 public auditThreshold = 5;
    bool public softwareInstalled;
    string public violationDetails;
    uint256 public violationDate;
    bool public remoteAccess;
    uint256 public auditResult;
    bool public transferStatus;
    mapping(address => bool) public customers;

    event AgreementSigned();
    event SoftwareInstalled();
    event AccessGranted(address customer);
    event SourceCodeHosted();
    event EscrowTriggered();
    event SourceCodeUsed(string usageType);
    event AnnualFeePaid();
    event IPOwnershipTransferred();
    event ContractRenewed();
    event ContractTransferred(address transferParty);
    event AuditChecked();
    event TerminationNotified();
    event AgreementTerminated();
    event IntellectualPropertyUsed();

    constructor() {
        partyA = Party("Commerce One", msg.sender, false);
        partyB = Party("Corio", address(0), false);
        currentState = State.Draft;
        IPRights = partyA.name;
        developmentOwnership = partyB.name;
    }

    modifier onlyInState(State _state) {
        require(currentState == _state, "Invalid state transition.");
        _;
    }
    
    modifier onlyParty(address _party) {
        require(msg.sender == _party, "Unauthorized party.");
        _;
    }

    function signAgreement() public onlyInState(State.Draft) {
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
            emit AgreementSigned();
        }
    }

    function installSoftware() public onlyInState(State.Active) onlyParty(partyB.wallet) {
        require(licenseStatus, "License not valid.");
        softwareInstalled = true;
        emit SoftwareInstalled();
    }

    function grantAccess(address _customer, bool _remoteAccess) public onlyInState(State.Active) onlyParty(partyB.wallet) {
        require(licenseStatus && _remoteAccess, "Unauthorized access attempt!");
        customers[_customer] = true;
        emit AccessGranted(_customer);
    }

    function sourceCodeHosting() public onlyInState(State.Active) onlyParty(partyA.wallet) {
        require(block.timestamp >= executionDate + 60 days && !sourceCodeHosted, "Hosting not possible.");
        sourceCodeHosted = true;
        emit SourceCodeHosted();
    }

    function escrowTrigger(string memory partyAStatus, string memory breachSeverity, bool secretAgreement, bool codeAccess) public onlyInState(State.Active) onlyParty(partyA.wallet) {
        require(keccak256(bytes(partyAStatus)) == keccak256("bankrupt") && keccak256(bytes(breachSeverity)) == keccak256("severe"), "Invalid conditions.");
        codeAccess = true;
        secretAgreement = true;
        emit EscrowTriggered();
    }

    function useSourceCode(bool secretAgreement, string memory usageType) public onlyInState(State.Active) onlyParty(partyB.wallet) {
        require(secretAgreement, "Unauthorized use of source code!");
        if (keccak256(bytes(usageType)) == keccak256("maintenance") || keccak256(bytes(usageType)) == keccak256("support")) {
            emit SourceCodeUsed(usageType);
        } else {
            revert("Unauthorized use of source code!");
        }
    }

    function payAnnualFee(uint256 _annualFee) public onlyInState(State.Active) onlyParty(partyB.wallet) {
        require(_annualFee > 0, "Invalid fee amount.");
        payable(partyA.wallet).transfer(_annualFee);
        emit AnnualFeePaid();
    }

    function ipOwnershipTransfer() public onlyInState(State.Active) {
        if (developmentSupport[0]) {
            IPRights = partyA.name;
        }
        if (developmentSupport[1]) {
            developmentOwnership = partyB.name;
        }
        emit IPOwnershipTransferred();
    }

    function contractRenewalCheck(uint256 endDate) public onlyInState(State.Active) {
        require(block.timestamp >= endDate && !isTerminated, "Cannot renew.");
        isRenewed = true;
        endDate += renewPeriod;
        emit ContractRenewed();
    }

    function transferContract(bool controlChange, bool isCompetitor, bool isCompetitorApproval, address transferParty) public onlyInState(State.Active) {
        require(controlChange, "Control must change.");
        if (!isCompetitor || (isCompetitor && isCompetitorApproval)) {
            transferStatus = true;
            emit ContractTransferred(transferParty);
        } else {
            revert("Cannot transfer to a competitor without written consent.");
        }
    }

    function auditCheck(string memory auditStatus, address _auditParty, uint256 auditResult, uint256 auditFee, uint256 endDate) public onlyInState(State.Active) {
        require(block.timestamp >= endDate + 3 * 365 days && auditParty != address(0), "Audit check unavailable.");
        auditParty = _auditParty;
        if (keccak256(bytes(auditStatus)) == keccak256("completed")) {
            if (auditResult > auditThreshold) {
                payable(auditParty).transfer(auditFee);
            }
            emit AuditChecked();
        } else {
            revert("Audit not yet completed.");
        }
    }

    function notifyTermination(uint256 endDate) public onlyInState(State.Active) {
        require(block.timestamp <= endDate - terminationNoticePeriod, "Notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit TerminationNotified();
    }

    function terminateAgreement(uint256 endDate) public onlyInState(State.Active) {
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Termination conditions not met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        remoteAccess = false;
        currentState = State.Terminated;
        emit AgreementTerminated();
    }

    function useIntellectualProperty(bool IPUsageCheck) public onlyInState(State.Active) {
        require(!IPUsageCheck, "IP usage is within contract scope.");
        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        currentState = State.Violated;
        emit IntellectualPropertyUsed();
    }
}

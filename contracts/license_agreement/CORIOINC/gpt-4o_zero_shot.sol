// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {

    // Events
    event AgreementSigned(string party);
    event SoftwareInstalled(address by);
    event AccessGranted(address customer);
    event SourceCodeHosted();
    event CodeEscrowTriggered();
    event SourceCodeUsage(string usageType);
    event AnnualFeePaid();
    event IPOwnershipTransferred();
    event ContractRenewed();
    event ContractTransferred(address to);
    event AuditCompleted();
    event TerminationNotified();
    event AgreementTerminated();
    event IntellectualPropertyViolation();

    // Parties
    struct Party {
        string name;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    address public auditParty;
    uint public signDate;
    uint public executionDate = 946684800; // "1999-10-29" in Unix timestamp
    uint public effectivePeriod = 5 * 365 days;
    bool public isRenewed = false;
    uint public renewPeriod = 1 * 365 days;
    uint public terminationNoticePeriod = 30 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated = false;
    bool public sourceCodeHosted = false;
    bool public licenseStatus = false;
    bool public softwareModificationStatus = false;
    uint public annualFee = 100000;
    string public IPRights;
    string public developmentOwnership;
    bool[2] public developmentSupport = [false, true]; // [continuousByA, independentByB]
    uint public auditThreshold = 5;
    bool public softwareInstalled = false;
    string public violationDetails;
    uint public violationDate;
    bool public remoteAccess = false;
    uint public auditResult;
    bool public transferStatus = false;
    mapping(address => bool) public customers;

    modifier onlyDuringEffectivePeriod() {
        require(block.timestamp >= executionDate && block.timestamp <= executionDate + effectivePeriod, "Not within effective period");
        _;
    }

    constructor() {
        partyA = Party("Commerce One", false);
        partyB = Party("Corio", false);
        IPRights = partyA.name;
        developmentOwnership = partyB.name;
    }

    function signAgreement() external onlyDuringEffectivePeriod {
        if (keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyA.name))) {
            partyA.signed = true;
            emit AgreementSigned(partyA.name);
        } else if (keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyB.name))) {
            partyB.signed = true;
            emit AgreementSigned(partyB.name);
        }
        
        if (partyA.signed && partyB.signed) {
            signDate = block.timestamp;
            licenseStatus = true;
            softwareModificationStatus = true;
        }
    }

    function installSoftware() external {
        require(licenseStatus, "License not granted");
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyB.name)), "Unauthorized actor");
        softwareInstalled = true;
        emit SoftwareInstalled(msg.sender);
    }

    function grantAccess(address customer) external {
        require(licenseStatus, "License not granted");
        require(remoteAccess, "Remote access is false");
        
        if (licenseStatus && remoteAccess) {
            customers[customer] = true;
            emit AccessGranted(customer);
        } else {
            revert("Unauthorized access attempt!");
        }
    }

    function sourceCodeHosting() external {
        require(block.timestamp > executionDate + 60 days, "Hosting not yet allowed");
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyA.name)), "Unauthorized actor");
        require(!sourceCodeHosted, "Source code already hosted");

        sourceCodeHosted = true;
        emit SourceCodeHosted();
    }

    function escrowTrigger(string memory partyAStatus, string memory breachSeverity, bool secretAgreement, bool codeAccess) external {
        require(keccak256(abi.encodePacked(partyAStatus)) == keccak256("bankrupt"), "PartyA not bankrupt");
        require(keccak256(abi.encodePacked(breachSeverity)) == keccak256("severe"), "Breach is not severe");
        
        codeAccess = true;
        secretAgreement = true;
        emit CodeEscrowTriggered();
    }

    function useSourceCode(bool secretAgreement, string memory usageType) external {
        require(secretAgreement, "Secret agreement is false");
        
        if (keccak256(abi.encodePacked(usageType)) == keccak256("maintenance") || keccak256(abi.encodePacked(usageType)) == keccak256("support")) {
            emit SourceCodeUsage(usageType);
        } else {
            revert("Unauthorized use of source code!");
        }
    }

    function payAnnualFee() external payable {
        require(msg.value == annualFee, "Incorrect fee sent");
        
        (bool sent, ) = payable(partyA.name).call{value: msg.value}("");
        require(sent, "Transfer failed");
        
        emit AnnualFeePaid();
    }

    function ipOwnershipTransfer() external {
        if (developmentSupport[0]) {
            IPRights = partyA.name;
        }
        if (developmentSupport[1]) {
            developmentOwnership = partyB.name;
        }
        
        emit IPOwnershipTransferred();
    }

    function contractRenewalCheck() external {
        require(block.timestamp > executionDate + effectivePeriod, "Contract not ended");
        require(!isTerminated, "Contract is terminated");

        isRenewed = true;
        executionDate += renewPeriod;
        emit ContractRenewed();
    }

    function transferContract(bool controlChange, bool isCompetitor, bool isCompetitorApproval, address transferParty) external {
        require(controlChange, "Control change not active");

        if (!isCompetitor || (isCompetitor && isCompetitorApproval)) {
            transferStatus = true;
            emit ContractTransferred(transferParty);
        } else {
            revert("Cannot transfer to a competitor without written consent.");
        }
    }

    function auditCheck(string memory auditStatus, address _auditParty, uint _auditResult, uint auditFee) external {
        require(block.timestamp > executionDate + effectivePeriod + 3 years, "Audit time not reached");
        require(_auditParty != address(0), "Invalid audit party");

        auditParty = _auditParty;
        
        if (keccak256(abi.encodePacked(auditStatus)) == keccak256("completed")) {
            if (_auditResult > auditThreshold) {
                (bool sent, ) = _auditParty.call{value: auditFee}("");
                require(sent, "Audit fee transfer failed");
            }
            emit AuditCompleted();
        } else {
            revert("Audit not yet completed.");
        }
    }

    function notifyTermination() external {
        require(block.timestamp < executionDate + effectivePeriod - terminationNoticePeriod, "Termination notice period elapsed");

        terminationNoticeDate = block.timestamp;
        emit TerminationNotified();
    }

    function terminateAgreement() external {
        require(block.timestamp < executionDate + effectivePeriod, "Contract already ended");
        require(terminationNoticeDate != 0, "Termination notice not recorded");

        terminationDate = block.timestamp;
        isTerminated = true;
        remoteAccess = false;
        emit AgreementTerminated();
    }

    function useIntellectualProperty(bool IPUsageCheck) external {
        require(!IPUsageCheck, "IP usage within contract scope");

        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        emit IntellectualPropertyViolation();
    }
}

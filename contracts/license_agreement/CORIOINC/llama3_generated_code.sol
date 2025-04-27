pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, completed, terminated, violated }

    address public partyA;
    address public partyB;
    address public auditParty;

    bool public partyASigned;
    bool public partyBSigned;
    bool public isTerminated;
    bool public isRenewed;
    bool public sourceCodeHosted;
    bool public licenseStatus;
    bool public softwareModificationStatus;
    bool public softwareInstalled;
    bool public transferStatus;
    bool public remoteAccess;

    uint public annualFee;
    uint public effectivePeriod;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    uint public auditThreshold;
    uint public auditFee;

    uint public signDate;
    uint public executionDate;
    uint public endDate;
    uint public terminationDate;
    uint public violationDate;

    string public violationDetails;
    string public IPRights;
    string public developmentOwnership;

    mapping(address => bool) public customers;

    event sign_agreement();
    event install_software();
    event grant_access(address customer);
    event source_code_hosting();
    event escrow_trigger();
    event use_source_code();
    event pay_annual_fee();
    event ip_ownership_transfer();
    event contract_renewal_check();
    event transfer_contract(address transferParty);
    event audit_check(address auditParty);
    event notify_termination();
    event terminate_agreement();
    event use_intellectual_property();
    event StateTransition(State from, State to);

    constructor() {
        partyA = payable(msg.sender);
        partyB = payable(address(0));
        auditParty = address(0);
        partyASigned = false;
        partyBSigned = false;
        isTerminated = false;
        isRenewed = false;
        sourceCodeHosted = false;
        licenseStatus = false;
        softwareModificationStatus = false;
        softwareInstalled = false;
        transferStatus = false;
        remoteAccess = false;
        annualFee = 100000;
        effectivePeriod = 5 * 365 days;
        renewPeriod = 1 * 365 days;
        terminationNoticePeriod = 30 days;
        auditThreshold = 5;
        auditFee = 0;
        signDate = 0;
        executionDate = 1640966400; // 1999-10-29
        endDate = executionDate + effectivePeriod;
        terminationDate = 0;
        violationDate = 0;
        violationDetails = "";
        IPRights = "Commerce One";
        developmentOwnership = "Corio";
        customers = {};
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned && block.timestamp >= executionDate && block.timestamp <= endDate) {
            signDate = block.timestamp;
            licenseStatus = true;
            softwareModificationStatus = true;
        }
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function installSoftware() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(licenseStatus, "License status is false.");
        softwareInstalled = true;
        emit install_software();
    }

    function grantAccess(address customer, bool remoteAccess) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(licenseStatus, "License status is false.");
        require(remoteAccess, "Remote access is false.");
        customers[customer] = true;
        emit grant_access(customer);
    }

    function sourceCodeHosting() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp >= executionDate + 60 days, "Source code hosting time not reached.");
        require(!sourceCodeHosted, "Source code already hosted.");
        sourceCodeHosted = true;
        emit source_code_hosting();
    }

    function escrowTrigger(string memory partyAStatus, string memory breachSeverity, bool secretAgreement, bool codeAccess) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(keccak256(abi.encodePacked(partyAStatus)) == keccak256(abi.encodePacked("bankrupt")), "Party A status is not bankrupt.");
        require(keccak256(abi.encodePacked(breachSeverity)) == keccak256(abi.encodePacked("severe")), "Breach severity is not severe.");
        codeAccess = true;
        secretAgreement = true;
        emit escrow_trigger();
    }

    function useSourceCode(bool secretAgreement, string memory usageType) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(secretAgreement, "Secret agreement is false.");
        if (keccak256(abi.encodePacked(usageType)) == keccak256(abi.encodePacked("maintenance")) || keccak256(abi.encodePacked(usageType)) == keccak256(abi.encodePacked("support"))) {
            emit use_source_code();
        } else {
            revert("Unauthorized use of source code!");
        }
    }

    function payAnnualFee() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(annualFee > 0, "Annual fee is zero.");
        payable(partyA).transfer(annualFee);
        emit pay_annual_fee();
    }

    function ipOwnershipTransfer(bool developmentSupport) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (developmentSupport) {
            IPRights = "Commerce One";
        } else {
            developmentOwnership = "Corio";
        }
        emit ip_ownership_transfer();
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= endDate && !isTerminated, "Contract not yet ended or terminated.");
        isRenewed = true;
        endDate += renewPeriod;
        emit contract_renewal_check();
    }

    function transferContract(bool controlChange, bool isCompetitor, bool isCompetitorApproval, address transferParty) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(controlChange, "Control change is false.");
        if (!isCompetitor || (isCompetitor && isCompetitorApproval)) {
            transferStatus = true;
            if (msg.sender == partyA) {
                partyA = payable(transferParty);
            } else {
                partyB = payable(transferParty);
            }
            emit transfer_contract(transferParty);
        } else {
            revert("Cannot transfer to a competitor without written consent.");
        }
    }

    function auditCheck(string memory auditStatus, address auditParty, uint auditResult, uint auditFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= endDate + 3 years && auditParty != address(0), "Audit not yet triggered.");
        auditParty = payable(auditParty);
        if (keccak256(abi.encodePacked(auditStatus)) == keccak256(abi.encodePacked("completed"))) {
            if (auditResult > auditThreshold) {
                payable(auditParty).transfer(auditFee);
            }
        } else {
            revert("Audit not yet completed.");
        }
        emit audit_check(auditParty);
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice period not yet reached.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Termination not yet triggered.");
        terminationDate = block.timestamp;
        isTerminated = true;
        remoteAccess = false;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function useIntellectualProperty(bool IPUsageCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!IPUsageCheck, "IP usage is within contract scope.");
        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        emit use_intellectual_property();
        emit StateTransition(State.active, State.violated);
    }
}

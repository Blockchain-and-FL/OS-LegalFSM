pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, completed, terminated, violated }

    address private partyA;
    address private partyB;
    address private auditParty;

    bool public partyASigned;
    bool public partyBSigned;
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
    string public IPRights;
    string public developmentOwnership;
    bool[2] public developmentSupport;
    uint public auditThreshold;
    bool public softwareInstalled;
    string public violationDetails;
    uint public violationDate;
    bool public remoteAccess;
    uint public auditResult;
    bool public transferStatus;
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
    event transfer_contract();
    event audit_check();
    event notify_termination();
    event terminate_agreement();
    event use_intellectual_property();

    constructor() {
        partyA = payable(msg.sender);
        partyB = payable(address(0));
        executionDate = 1572345600; // 1999-10-29
        effectivePeriod = 5 * 365 days;
        annualFee = 100000;
        IPRights = "Commerce One";
        developmentOwnership = "Corio";
        developmentSupport = [false, true];
        auditThreshold = 5;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned && block.timestamp >= executionDate && block.timestamp <= executionDate + effectivePeriod) {
            signDate = block.timestamp;
            licenseStatus = true;
            softwareModificationStatus = true;
        }
        currentState = State.active;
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

    function escrowTrigger(bool partyAStatus, uint breachSeverity, bool secretAgreement, bool codeAccess) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(partyAStatus == "bankrupt", "Party A status is not bankrupt.");
        require(breachSeverity == 2, "Breach severity is not severe.");
        codeAccess = true;
        secretAgreement = true;
        emit escrow_trigger();
    }

    function useSourceCode(bool secretAgreement, string memory usageType) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(secretAgreement, "Secret agreement is false.");
        if (usageType == "maintenance" || usageType == "support") {
            emit use_source_code();
        } else {
            revert("Unauthorized use of source code!");
        }
    }

    function payAnnualFee(uint amount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(amount > 0, "Annual fee is zero.");
        safeTransfer(payable(partyA), amount);
        emit pay_annual_fee();
    }

    function ipOwnershipTransfer(bool developmentSupport) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (developmentSupport[0]) {
            IPRights = "Commerce One";
        } else {
            developmentOwnership = "Corio";
        }
        emit ip_ownership_transfer();
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= executionDate + effectivePeriod, "Contract renewal time not reached.");
        require(!isTerminated, "Contract is already terminated.");
        isRenewed = true;
        executionDate += renewPeriod;
        emit contract_renewal_check();
    }

    function transferContract(bool controlChange, bool isCompetitor, bool isCompetitorApproval, address transferParty) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(controlChange, "Control change is false.");
        if (!isCompetitor || (isCompetitor && isCompetitorApproval)) {
            transferStatus = true;
            if (msg.sender == partyA) {
                partyA = transferParty;
            } else {
                partyB = transferParty;
            }
        } else {
            revert("Cannot transfer to a competitor without written consent.");
        }
        emit transfer_contract();
    }

    function auditCheck(uint auditStatus, address auditParty, uint auditResult, uint auditThreshold, uint auditFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= executionDate + 3 years, "Audit time not reached.");
        require(auditParty != address(0), "Audit party is null.");
        auditParty = payable(auditParty);
        if (auditStatus == 1) {
            if (auditResult > auditThreshold) {
                safeTransfer(auditParty, auditFee);
            }
        } else {
            revert("Audit not yet completed.");
        }
        emit audit_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= executionDate + effectivePeriod - terminationNoticePeriod, "Termination notice time not reached.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= executionDate + effectivePeriod, "Termination time not reached.");
        require(terminationNoticeDate != 0, "Termination notice date is null.");
        terminationDate = block.timestamp;
        isTerminated = true;
        remoteAccess = false;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function useIntellectualProperty(bool IPUsageCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!IPUsageCheck, "IP usage is within contract scope.");
        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        currentState = State.violated;
        emit use_intellectual_property();
        emit StateTransition(State.active, State.violated);
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

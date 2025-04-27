pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, completed, terminated, violated }
    State public currentState;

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
    bool public remoteAccess;
    bool public transferStatus;

    uint public signDate;
    uint public executionDate;
    uint public effectivePeriod;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    uint public terminationDate;
    uint public annualFee;
    uint public auditThreshold;
    uint public auditFee;
    uint public auditResult;
    uint public violationDate;
    string public IPRights;
    string public developmentOwnership;
    uint public terminationNoticeDate;

    string public violationDetails;
    string public partyAName;
    string public partyBName;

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
    event StateTransition(State, State);

    constructor() {
        partyAName = "Commerce One";
        partyBName = "Corio";
        partyASigned = false;
        partyBSigned = false;
        auditParty = address(0);
        signDate = 0;
        executionDate = 1572345600; // 1999-10-29
        effectivePeriod = 5 * 365 days;
        renewPeriod = 1 * 365 days;
        terminationNoticePeriod = 30 days;
        terminationDate = 0;
        isTerminated = false;
        sourceCodeHosted = false;
        licenseStatus = false;
        softwareModificationStatus = false;
        softwareInstalled = false;
        remoteAccess = false;
        transferStatus = false;
        annualFee = 100000;
        auditThreshold = 5;
        auditFee = 0;
        auditResult = 0;
        violationDetails = "";
        currentState = State.draft;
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
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
        currentState = State.active;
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

    function payAnnualFee(uint amount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(amount > 0, "Annual fee is zero.");
        payable(partyA).transfer(amount);
        emit pay_annual_fee();
    }

    function ipOwnershipTransfer(bool developmentSupport) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (developmentSupport) {
            IPRights = partyAName;
        } else {
            developmentOwnership = partyBName;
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

    function auditCheck(string memory auditStatus, address auditParty, uint auditResult, uint auditFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= executionDate + 3 * 365 days , "Audit time not reached.");
        require(auditParty != address(0), "Audit party is null.");
        auditParty = auditParty;
        if (keccak256(abi.encodePacked(auditStatus)) == keccak256(abi.encodePacked("completed"))) {
            if (auditResult > auditThreshold) {
                payable(auditParty).transfer(auditFee);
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
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
        currentState = State.terminated;
    }

    function useIntellectualProperty(bool IPUsageCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!IPUsageCheck, "IP usage is within contract scope.");
        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        emit use_intellectual_property();
        emit StateTransition(State.active, State.violated);
        currentState = State.violated;
    }
}

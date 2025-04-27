pragma solidity ^0.8.0;

contract Agreement {
    // State definitions
    enum State { draft, active, completed, terminated, violated }
    State public currentState;

    // Party definitions
    address public partyA;
    address public partyB;
    address public auditParty;

    // Contract variables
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
    address public IPRights;
    address public developmentOwnership;
    bool public developmentSupport; // [continuousByA, independentByB]
    uint public auditThreshold;
    bool public softwareInstalled;
    string public violationDetails;
    uint public violationDate;
    bool public remoteAccess;
    uint public auditResult;
    bool public transferStatus;
    mapping(address => bool) public customers;

    // Events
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
    event StateTransition(State from, State to);

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only party A can perform this action.");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only party B can perform this action.");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only either party can perform this action.");
        _;
    }

    // Functions
    constructor() {
        partyA = payable(msg.sender);
        partyB = payable(address(0)); // Initialize with a null address
        executionDate = 1572345600; // October 29, 1999
        effectivePeriod = 1825 days; // 5 years
        annualFee = 100000;
        IPRights = partyA;
        developmentOwnership = partyB;
        developmentSupport = [false, true]; // [continuousByA, independentByB]
        auditThreshold = 5;
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned && block.timestamp >= executionDate) {
            signDate = block.timestamp;
            licenseStatus = true;
            softwareModificationStatus = true;
        }
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function installSoftware() public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(licenseStatus, "Software not licensed.");
        softwareInstalled = true;
        emit install_software();
    }

    function grantAccess(address customer, bool remoteAccessFlag) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(licenseStatus, "Software not licensed.");
        require(remoteAccessFlag, "Unauthorized access attempt!");
        customers[customer] = true;
        emit grant_access(customer);
    }

    function sourceCodeHosting() public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= executionDate + 60 days, "Source code hosting not yet available.");
        require(!sourceCodeHosted, "Source code already hosted.");
        sourceCodeHosted = true;
        emit source_code_hosting();
    }

    function escrowTrigger(bool partyAStatus, uint breachSeverity, bool secretAgreement, bool codeAccess) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(partyAStatus == "bankrupt", "Party A is not bankrupt.");
        require(breachSeverity == 1, "Breach severity is not severe.");
        codeAccess = true;
        secretAgreement = true;
        emit escrow_trigger();
    }

    function useSourceCode(bool secretAgreementFlag, string calldata usageType) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(secretAgreementFlag, "Unauthorized use of source code!");
        if (usageType == "maintenance" || usageType == "support") {
            emit use_source_code();
        } else {
            revert("Unauthorized use of source code!");
        }
    }

    function payAnnualFee(uint amount) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(amount > 0, "Annual fee is zero.");
        safeTransfer(payable(partyA), amount);
        emit pay_annual_fee();
    }

    function ipOwnershipTransfer(bool developmentSupportFlag) public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        if (developmentSupportFlag) {
            IPRights = partyA;
        } else {
            developmentOwnership = partyB;
        }
        emit ip_ownership_transfer();
    }

    function contractRenewalCheck() public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= executionDate + effectivePeriod, "Contract not yet expired.");
        require(!isTerminated, "Contract already terminated.");
        isRenewed = true;
        executionDate = executionDate + renewPeriod;
        emit contract_renewal_check();
    }

    function transferContract(bool controlChangeFlag, bool isCompetitorFlag, bool isCompetitorApprovalFlag, address transferParty) public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(controlChangeFlag, "Control change not authorized.");
        if ((isCompetitorFlag && isCompetitorApprovalFlag) || !isCompetitorFlag) {
            transferStatus = true;
            partyA = transferParty;
        } else {
            revert("Cannot transfer to a competitor without written consent.");
        }
        emit transfer_contract();
    }

    function auditCheck(uint auditStatus, address auditPartyAddress, uint auditResultValue, uint auditThresholdValue, uint auditFeeValue) public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= executionDate + 3 years, "Audit not yet available.");
        require(auditPartyAddress != address(0), "Audit party not designated.");
        auditParty = payable(auditPartyAddress);
        if (auditStatus == 1) {
            if (auditResultValue > auditThresholdValue) {
                safeTransfer(payable(auditParty), auditFeeValue);
            }
        } else {
            revert("Audit not yet completed.");
        }
        emit audit_check();
    }

    function notifyTermination() public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= executionDate - terminationNoticePeriod, "Termination notice not yet available.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= terminationNoticeDate, "Termination notice not yet sent.");
        terminationDate = block.timestamp;
        isTerminated = true;
        remoteAccess = false;
        emit terminate_agreement();
    }

    function useIntellectualProperty(bool IPUsageCheckFlag) public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(!IPUsageCheckFlag, "IP usage not authorized.");
        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        currentState = State.violated;
        emit use_intellectual_property();
        emit StateTransition(State.active, State.violated);
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        recipient.transfer(amount);
    }
}

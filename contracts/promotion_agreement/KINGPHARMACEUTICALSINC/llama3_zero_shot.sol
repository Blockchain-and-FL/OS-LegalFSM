pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    address private auditor;
    uint private executionDate;
    uint private effectivePeriod;
    bool private isRenewed;
    uint private endDate;
    uint private renewPeriod;
    uint private renewNoticePeriod;
    uint private terminationNoticeDate;
    uint private terminationDate;
    uint private exclusiveOptionDeadline;
    bool private licenseGranted;
    uint private evaluationPeriod;
    uint[] private PDEQuarterlyStatus;
    uint private lastPdeDate;
    string private violationDetails;
    uint private violationDate;
    bool private isTerminated;
    string private territory;
    bool private auditErrors;
    bool private transferRights;
    bool private failSupply;
    uint private salesRoyalty;
    uint[] private salePercentages;

    // Events
    event SignAgreement(address indexed party);
    event ContractRenewalCheck(bool isRenewNotice);
    event PDERecord(uint[] PDEQuarterlyStatus);
    event PDEViolationCheck();
    event AuditRecords(uint auditFee);
    event GrantLicense();
    event TransferProduction();
    event PostTerminationRoyalty(uint salesRoyalty, uint[] salePercentages);
    event BrandInfringement();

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
        require(msg.sender == partyA || msg.sender == partyB, "Only either party A or B can perform this action");
        _;
    }

    // Constructor
    constructor() {
        partyA = address(0); // Replace with actual party A address
        partyB = address(0); // Replace with actual party B address
        auditor = address(0); // Replace with actual auditor address
        executionDate = 0;
        effectivePeriod = 5 * 365 days;
        renewPeriod = 12 * 30 days;
        renewNoticePeriod = 120 days;
        evaluationPeriod = 30 days;
        territory = "Defined Territory";
        salesRoyalty = 0;
        salePercentages = [50, 50];
    }

    // State transitions
    function signAgreement() public {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            exclusiveOptionDeadline = executionDate + 180 days;
            endDate = executionDate + effectivePeriod;
            lastPdeDate = executionDate + 90 days;
        }
        emit SignAgreement(msg.sender);
    }

    function contractRenewalCheck(bool isRenewNotice) public {
        require(block.timestamp > endDate - renewNoticePeriod, "Renewal notice period not met");
        if (isRenewNotice) {
            isRenewed = true;
            endDate = endDate + renewPeriod;
        } else {
            isTerminated = true;
        }
        emit ContractRenewalCheck(isRenewNotice);
    }

    function pdeRecord(uint[] memory _PDEQuarterlyStatus) public onlyPartyA {
        require(block.timestamp > lastPdeDate, "PDE record submission period not met");
        PDEQuarterlyStatus = _PDEQuarterlyStatus;
        lastPdeDate = lastPdeDate + 90 days;
        emit PDERecord(_PDEQuarterlyStatus);
    }

    function pdeViolationCheck() public onlyPartyA {
        if (PDEQuarterlyStatus.length >= 6 && PDEQuarterlyStatus[PDEQuarterlyStatus.length - 1] == 0 && PDEQuarterlyStatus[PDEQuarterlyStatus.length - 2] == 0 && PDEQuarterlyStatus[PDEQuarterlyStatus.length - 3] == 0) {
            violationDate = block.timestamp;
            violationDetails = "PDE requirements failed in 3 of the last 6 quarters";
            isTerminated = true;
        }
        emit PDEViolationCheck();
    }

    function auditRecords(uint auditFee) public onlyEitherParty {
        require(auditErrors, "Audit errors not detected");
        violationDetails = "Audit discrepancies over 5%";
        violationDate = block.timestamp;
        payable(auditor).transfer(auditFee);
        emit AuditRecords(auditFee);
    }

    function grantLicense() public onlyPartyB {
        require(block.timestamp < exclusiveOptionDeadline, "Exclusive option deadline not met");
        licenseGranted = true;
        emit GrantLicense();
    }

    function transferProduction(bool failSupply) public onlyPartyB {
        require(failSupply, "Production rights not transferred due to supply delay");
        transferRights = true;
        violationDetails = "Production rights transferred due to supply delay";
        emit TransferProduction();
    }

    function postTerminationRoyalty(uint _salesRoyalty, uint[] memory _salePercentages) public onlyPartyA {
        require(isTerminated, "Contract not terminated");
        salesRoyalty = _salesRoyalty;
        salePercentages = _salePercentages;
        payable(partyA).transfer(salesRoyalty * salePercentages[0]);
        payable(partyB).transfer(salesRoyalty * salePercentages[1]);
        emit PostTerminationRoyalty(_salesRoyalty, _salePercentages);
    }

    function brandInfringement(bool brandInfringement) public onlyEitherParty {
        require(brandInfringement, "Trademark usage post-termination not detected");
        violationDetails = "Trademark usage post-termination";
        violationDate = block.timestamp;
        isTerminated = true;
        emit BrandInfringement();
    }
}

pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    uint private executionDate;
    uint private endDate;
    uint private terminationDate;
    uint private terminationNoticeDate;
    uint private violatedDate;
    bool private competingProductsRestriction;
    bool private isRenewed;
    bool private auditRights;
    uint private auditProvideDate;
    address private patentOwnership;
    uint private safetyReportRetentionPeriod;
    uint private annualSalesThreshold;
    uint private lowerPercentage;
    uint private higherPercentage;
    uint private promotionFee;

    // Events
    event SignAgreement(address indexed party);
    event TerminateWrittenNotice(uint terminationNoticeDate);
    event TerminateAgreement(uint terminationDate);
    event RenewAgreement(uint endDate);
    event CheckCompetingProductsUsage(uint violatedDate);
    event CalculateAnnualPromotionFee(uint promotionFee);
    event AuditProvide(uint auditProvideDate);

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
        partyA = address(0x123456); // Replace with actual party A address
        partyB = address(0x789012); // Replace with actual party B address
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        endDate = 0;
        terminationDate = 0;
        terminationNoticeDate = 0;
        violatedDate = 0;
        competingProductsRestriction = true;
        isRenewed = false;
        auditRights = true;
        auditProvideDate = 0;
        patentOwnership = partyA;
        safetyReportRetentionPeriod = 10 * 365 days;
        annualSalesThreshold = 1000000;
        lowerPercentage = 5;
        higherPercentage = 10;
        promotionFee = 0;
    }

    // State transitions
    function signAgreement() public onlyEitherParty {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            endDate = executionDate + 5 * 365 days;
        }
        emit SignAgreement(msg.sender);
    }

    function terminateWrittenNotice() public onlyEitherParty {
        require(block.timestamp < endDate - 90 days, "Termination notice period has not been met");
        terminationNoticeDate = block.timestamp;
        emit TerminateWrittenNotice(terminationNoticeDate);
    }

    function terminateAgreement() public onlyEitherParty {
        require(terminationNoticeDate != 0, "Termination notice has not been sent");
        terminationDate = block.timestamp;
        emit TerminateAgreement(terminationDate);
    }

    function renewAgreement() public onlyEitherParty {
        require(terminationNoticeDate == 0 && block.timestamp > endDate, "Renewal conditions have not been met");
        endDate = endDate + 3 * 365 days;
        isRenewed = true;
        emit RenewAgreement(endDate);
    }

    function checkCompetingProductsUsage(bool competingProductsRestriction) public onlyPartyB {
        require(competingProductsRestriction, "Competing products restriction is not enabled");
        violatedDate = block.timestamp;
        emit CheckCompetingProductsUsage(violatedDate);
    }

    function calculateAnnualPromotionFee(uint annualSalesRevenue) public onlyPartyB {
        require(annualSalesRevenue > annualSalesThreshold, "Annual sales revenue is below threshold");
        if (annualSalesRevenue > annualSalesThreshold) {
            promotionFee = annualSalesRevenue * higherPercentage / 100;
        } else {
            promotionFee = annualSalesRevenue * lowerPercentage / 100;
        }
        emit CalculateAnnualPromotionFee(promotionFee);
    }

    function auditProvide(bool auditCheck) public onlyPartyB {
        require(block.timestamp > endDate + safetyReportRetentionPeriod && auditCheck, "Audit conditions have not been met");
        auditProvideDate = block.timestamp;
        emit AuditProvide(auditProvideDate);
    }
}

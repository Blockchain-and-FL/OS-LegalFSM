pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    uint256 private executionDate;
    uint256 private endDate;
    uint256 private renewalPeriod;
    uint256 private terminationNoticePeriod;
    bool private competingProductsRestriction;
    bool private auditRights;
    uint256 private auditPeriod;
    uint256 private seasonAdThreshold;
    uint256 private addTotalDemand;
    uint256 private payPercentage;
    uint256 private recommendFee;
    bool private partyASigned;
    bool private partyBSigned;
    bool private isRenewed;
    uint256 private nextIncomePayDate;
    uint256 private nextAdFeeDate;
    uint256 private terminationDate;
    uint256 private violationDate;
    uint256 private auditProvideDate;
    bool private transferStatus;
    address private transferParty;
    uint256 private addTotalFee;
    uint256[] private incomes;
    uint256 private dataOwnership;

    // Events
    event SignAgreement(address indexed party);
    event RenewAgreement();
    event TerminateAgreement();
    event BreachAdvertisement();
    event TransferApproval(address indexed party);
    event TransferContract(address indexed party);
    event PayOnSuccessCandidate();
    event PayIncome(uint256 amount);
    event AdFeeRequirements();
    event AdFeeViolate();
    event AuditProvide();

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only party A can call this function");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only party B can call this function");
        _;
    }

    // Constructor
    constructor() {
        partyA = address("VerticalNet");
        partyB = address("LeadersOnline");
        executionDate = 946684800; // 2000-03-15
        endDate = 991948800; // 2001-06-15
        renewalPeriod = 365 days;
        terminationNoticePeriod = 90 days;
        competingProductsRestriction = true;
        auditRights = true;
        auditPeriod = 12 * 30 days;
        seasonAdThreshold = 1000000;
        addTotalDemand = 10000000;
        payPercentage = 15;
        recommendFee = 1000;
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
            nextIncomePayDate = executionDate + 30 days;
            nextAdFeeDate = executionDate + 120 days;
        }
        emit SignAgreement(msg.sender);
    }

    function renewAgreement(bool renewApproval) public onlyPartyA {
        require(block.timestamp < endDate && renewApproval, "Invalid renewal request");
        isRenewed = true;
        endDate += renewalPeriod;
        emit RenewAgreement();
    }

    function terminateAgreement() public {
        require(terminationNoticeDate != 0, "Termination notice date not set");
        terminationDate = block.timestamp;
        dataOwnership.push(partyA);
        dataOwnership.push(partyB);
        emit TerminateAgreement();
    }

    function breachAdvertisement(bool competitorAdvertisement) public {
        require(competitorAdvertisement, "Invalid breach advertisement");
        violationDate = block.timestamp;
        emit BreachAdvertisement();
    }

    function transferApproval(bool writtenApproval) public onlyPartyB {
        require(writtenApproval, "Invalid transfer approval");
        emit TransferApproval(msg.sender);
    }

    function transferContract(bool writtenApproval, bool isCompetitor, address transferParty) public onlyPartyA {
        require(controlChange && !isCompetitor && writtenApproval, "Invalid transfer contract");
        transferStatus = true;
        transferParty = transferParty;
        emit TransferContract(transferParty);
    }

    function payOnSuccessCandidate(bool recommendCheck) public onlyPartyB {
        require(recommendCheck, "Invalid payment request");
        payable(partyA).transfer(recommendFee);
        recommendCheck = false;
        emit PayOnSuccessCandidate();
    }

    function payIncome(uint256 income) public onlyPartyB {
        require(block.timestamp > nextIncomePayDate, "Invalid payment request");
        payable(partyA).transfer(income * payPercentage / 100);
        incomes.push(income);
        nextIncomePayDate += 30 days;
        emit PayIncome(income);
    }

    function adFeeRequirements(uint256 adFee) public onlyPartyB {
        require(block.timestamp > nextAdFeeDate && adFee > seasonAdThreshold, "Invalid ad fee request");
        payable(partyA).transfer(adFee);
        addTotalFee += adFee;
        nextAdFeeDate += 120 days;
        emit AdFeeRequirements();
    }

    function adFeeViolate() public onlyPartyB {
        require(block.timestamp > endDate && addTotalFee < addTotalDemand, "Invalid ad fee violation");
        violationDate = block.timestamp;
        emit AdFeeViolate();
    }

    function auditProvide(bool auditCheck) public onlyPartyB {
        require(block.timestamp > nextIncomePayDate - 30 days && auditCheck, "Invalid audit request");
        auditProvideDate = block.timestamp;
        emit AuditProvide();
    }
}

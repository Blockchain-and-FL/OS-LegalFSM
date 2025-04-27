// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public effectivePeriod = 5 * 365 days;
    uint256 public renewalPeriod = 3 * 365 days;
    uint256 public terminationNoticePeriod = 90 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public violatedDate;
    bool public competingProductsRestriction = true;
    bool public isRenewed = false;
    uint256 public auditProvideDate;
    uint256 public safetyReportRetentionPeriod = 10 * 365 days;
    uint256 public annualSalesThreshold = 1000000;
    uint256 public lowerPercentage = 5;
    uint256 public higherPercentage = 10;
    uint256 public promotionFee;

    event SignAgreement();
    event TerminateWrittenNotice();
    event TerminateAgreement();
    event RenewAgreement();
    event CheckCompetingProductsUsage();
    event CalculateAnnualPromotionFee();
    event AuditProvide();
    event StateTransition(State previousState, State newState);

    modifier onlyAddr() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized");
        _;
    }

    modifier inState(State state) {
        require(currentState == state, "Invalid state transition.");
        _;
    }

    modifier checkTimestamp(uint256 date, uint256 period) {
        require(block.timestamp <= date - period, "Action time passed.");
        _;
    }

    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA = Party("SIGA", _partyAWallet, false);
        partyB = Party("MMT", _partyBWallet, false);
        currentState = State.Draft;
    }

    function signAgreement() public onlyAddr inState(State.Draft) {
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit SignAgreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function terminateWrittenNotice() public onlyAddr inState(State.Active) checkTimestamp(endDate, terminationNoticePeriod) {
        terminationNoticeDate = block.timestamp;
        emit TerminateWrittenNotice();
    }

    function terminateAgreement() public inState(State.Active) {
        require(terminationNoticeDate != 0, "Termination notice date not recorded.");
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function renewAgreement() public onlyAddr inState(State.Active) {
        require(terminationNoticeDate == 0, "Termination notice exists.");
        require(block.timestamp > endDate, "Agreement period not reached.");
        endDate = endDate + renewalPeriod;
        isRenewed = true;
        emit RenewAgreement();
    }

    function checkCompetingProductsUsage() public inState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized");
        require(competingProductsRestriction, "No competing product restriction.");
        violatedDate = block.timestamp;
        currentState = State.Violated;
        emit CheckCompetingProductsUsage();
        emit StateTransition(State.Active, State.Violated);
    }

    function calculateAnnualPromotionFee(uint256 annualSalesRevenue) public inState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized");
        require(annualSalesRevenue > annualSalesThreshold, "Annual sales revenue below threshold.");
        
        if (annualSalesRevenue > annualSalesThreshold) {
            promotionFee = (annualSalesRevenue * higherPercentage) / 100;
        } else {
            promotionFee = (annualSalesRevenue * lowerPercentage) / 100;
        }

        emit CalculateAnnualPromotionFee();
    }

    function auditProvide(bool auditCheck) public inState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized");
        require(block.timestamp >= endDate + safetyReportRetentionPeriod, "Audit period not reached.");
        require(auditCheck, "Audit check failed.");
        auditProvideDate = block.timestamp;
        emit AuditProvide();
    }
}
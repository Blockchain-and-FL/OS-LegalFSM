// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated, Violated }

    struct Party {
        string name;
        bool signed;
        address payable wallet;
    }

    Party public partyA;
    Party public partyB;

    State public currentState;
    uint256 public executionDate;
    uint256 public endDate;
    uint256 public terminationDate;
    uint256 public terminationNoticeDate;
    uint256 public violatedDate;
    uint256 public auditProvideDate;
    uint256 public promotionFee;

    bool public isRenewed;
    bool public competingProductsRestriction;
    bool public auditRights;

    uint256 public constant effectivePeriod = 5 * 365 days;
    uint256 public constant renewalPeriod = 3 * 365 days;
    uint256 public constant terminationNoticePeriod = 90 days;
    uint256 public constant safetyReportRetentionPeriod = 10 * 365 days;
    uint256 public constant annualSalesThreshold = 1000000;
    uint256 public constant lowerPercentage = 5;
    uint256 public constant higherPercentage = 10;
    
    event StateTransition(State from, State to);
    event SignAgreement();
    event TerminateWrittenNotice();
    event TerminateAgreement();
    event RenewAgreement();
    event CheckCompetingProductsUsage();
    event CalculateAnnualPromotionFee();
    event AuditProvide();

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA = Party("SIGA", false, _partyAWallet);
        partyB = Party("MMT", false, _partyBWallet);
        currentState = State.Draft;
        competingProductsRestriction = true;
        auditRights = true;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");
        
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

        emit SignAgreement();
    }

    function terminateWrittenNotice() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice period passed.");
        
        terminationNoticeDate = block.timestamp;
        emit TerminateWrittenNotice();
    }

    function terminateAgreement() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice date not set.");
        
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function renewAgreement() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(terminationNoticeDate == 0, "Termination notice date is set.");
        require(block.timestamp > endDate, "End date not reached.");

        endDate += renewalPeriod;
        isRenewed = true;
        emit RenewAgreement();
    }

    function checkCompetingProductsUsage(bool _competingProductsRestriction) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(_competingProductsRestriction, "Competing products restriction is false.");
        
        violatedDate = block.timestamp;
        currentState = State.Violated;
        emit CheckCompetingProductsUsage();
        emit StateTransition(State.Active, State.Violated);
    }

    function calculateAnnualPromotionFee(uint256 annualSalesRevenue) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(annualSalesRevenue > annualSalesThreshold, "Annual sales revenue does not exceed threshold.");
        
        if (annualSalesRevenue > annualSalesThreshold) {
            promotionFee = (annualSalesRevenue * higherPercentage) / 100;
        } else {
            promotionFee = (annualSalesRevenue * lowerPercentage) / 100;
        }
        
        emit CalculateAnnualPromotionFee();
    }

    function auditProvide(bool auditCheck) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > endDate + safetyReportRetentionPeriod, "Safety report retention period not reached.");
        require(auditCheck, "Audit check is false.");
        
        auditProvideDate = block.timestamp;
        emit AuditProvide();
    }
}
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

    uint public executionDate;
    uint public endDate;
    uint public renewalPeriod;
    uint public terminationNoticePeriod;
    bool public competingProductsRestriction;
    bool public auditRights;
    uint public auditPeriod;
    uint public seasonAdThreshold;
    uint public addTotalDemand;
    uint public payPercentage;
    uint public recommendFee;
    
    uint public nextIncomePayDate;
    uint public nextAdFeeDate;
    bool public isRenewed;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public violationDate;
    uint public auditProvideDate;
    bool public transferStatus;
    uint public addTotalFee;
    uint[] public incomes;
    
    event StateTransition(State from, State to);
    event SignAgreement();
    event RenewAgreement();
    event TerminateAgreement();
    event BreachAdvertisement();
    event TransferApproval();
    event TransferContract();
    event PayOnSuccessCandidate();
    event PayIncome();
    event AdFeeRequirements();
    event AdFeeViolate();
    event AuditProvide();

    constructor() {
        partyA = Party("VerticalNet", payable(msg.sender), false);
        partyB = Party("LeadersOnline", payable(msg.sender), false);
        executionDate = block.timestamp;
        endDate = block.timestamp + 365 days;
        renewalPeriod = 365 days;
        terminationNoticePeriod = 90 days;
        competingProductsRestriction = true;
        auditRights = true;
        auditPeriod = 12 * 30 days;
        seasonAdThreshold = 1000000;
        addTotalDemand = 10000000;
        payPercentage = 15;
        recommendFee = 1000;
        currentState = State.Draft;
    }

    modifier onlyInState(State _state) {
        require(currentState == _state, "Invalid state transition.");
        _;
    }

    function signAgreement() public onlyInState(State.Draft) {
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            nextIncomePayDate = executionDate + 30 days;
            nextAdFeeDate = executionDate + 120 days;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit SignAgreement();
    }

    function renewAgreement(bool renewApproval) public onlyInState(State.Active) {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp < endDate, "End date passed.");
        require(renewApproval, "Renewal not approved.");
        isRenewed = true;
        endDate += renewalPeriod;
        emit RenewAgreement();
    }

    function terminateAgreement() public onlyInState(State.Active) {
        require(terminationNoticeDate != 0, "Termination notice not given.");
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function breachAdvertisement(bool competitorAdvertisement) public onlyInState(State.Active) {
        require(competitorAdvertisement, "No competitor advertisement breach.");
        violationDate = block.timestamp;
        currentState = State.Violated;
        emit BreachAdvertisement();
        emit StateTransition(State.Active, State.Violated);
    }

    function transferApproval(bool writtenApproval) public onlyInState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(writtenApproval, "Approval not written.");
        emit TransferApproval();
    }

    function transferContract(bool writtenApproval, bool isCompetitor, address payable transferParty, bool controlChange) public onlyInState(State.Active) {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(controlChange, "No control change.");
        require(!isCompetitor, "Transfer to competitor not allowed.");
        require(writtenApproval, "Approval not written.");
        transferStatus = true;
        if (transferParty != address(0)) {
            partyA.wallet = transferParty;
        }
        emit TransferContract();
    }

    function payOnSuccessCandidate(bool recommendCheck) public onlyInState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(recommendCheck, "Recommendation check failed.");
        safeTransfer(partyA.wallet, recommendFee);
        recommendCheck = false;
        emit PayOnSuccessCandidate();
    }

    function payIncome(uint income) public onlyInState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > nextIncomePayDate, "Income pay date not reached.");
        uint payment = (income * payPercentage) / 100;
        safeTransfer(partyA.wallet, payment);
        incomes.push(income);
        nextIncomePayDate += 30 days;
        emit PayIncome();
    }

    function adFeeRequirements(uint adFee) public onlyInState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > nextAdFeeDate, "Ad fee date not reached.");
        require(adFee > seasonAdThreshold, "Ad fee below threshold.");
        safeTransfer(partyA.wallet, adFee);
        addTotalFee += adFee;
        nextAdFeeDate += 120 days;
        emit AdFeeRequirements();
    }

    function adFeeViolate() public onlyInState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > endDate, "End date not passed.");
        require(addTotalFee < addTotalDemand, "Ad fee demand met.");
        violationDate = block.timestamp;
        currentState = State.Terminated;
        emit AdFeeViolate();
        emit StateTransition(State.Active, State.Terminated);
    }

    function auditProvide(bool auditCheck) public onlyInState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= nextIncomePayDate - 30 days + auditPeriod, "Audit period expired.");
        require(auditCheck, "Audit check failed.");
        auditProvideDate = block.timestamp;
        emit AuditProvide();
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        require(address(this).balance >= amount, "Insufficient balance.");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }

    receive() external payable {}
}
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint public executionDate;
    uint public endDate = 1623715200; // 2001-06-15
    uint public nextIncomePayDate;
    uint public nextAdFeeDate;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public violationDate;
    uint public auditProvideDate;
    uint public addTotalFee;
    uint public incomes;
    uint public renewalPeriod = 365 days;
    uint public terminationNoticePeriod = 90 days;
    bool public isRenewed;
    bool public competingProductsRestriction = true;
    bool public auditRights = true;
    uint public auditPeriod = 12 * 30 days;
    uint public seasonAdThreshold = 1000000;
    uint public addTotalDemand = 10000000;
    uint public payPercentage = 15; // 15%
    uint public recommendFee = 1000;
    bool public transferStatus;
    
    event StateTransition(State from, State to);
    event sign_agreement();
    event renew_agreement();
    event terminate_agreement();
    event breach_advertisement();
    event transfer_approval();
    event transfer_contract();
    event pay_on_success_candidate();
    event pay_income();
    event ad_fee_requirements();
    event ad_fee_violate();
    event audit_provide();

    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA = Party("VerticalNet", _partyAWallet, false);
        partyB = Party("LeadersOnline", _partyBWallet, false);
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        require(partyA.signed && partyB.signed, "Both parties must sign.");
        executionDate = block.timestamp;
        nextIncomePayDate = executionDate + 30 days;
        nextAdFeeDate = executionDate + 120 days;
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function renewAgreement(bool renewApproval) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp < endDate, "End date passed.");
        require(renewApproval, "Renewal not approved.");
        isRenewed = true;
        endDate += renewalPeriod;
        emit renew_agreement();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not set.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function breachAdvertisement(bool competitorAdvertisement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(competitorAdvertisement, "No advertisement breach.");
        violationDate = block.timestamp;
        currentState = State.violated;
        emit breach_advertisement();
        emit StateTransition(State.active, State.violated);
    }

    function transferApproval(bool writtenApproval) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(writtenApproval, "Approval not granted.");
        emit transfer_approval();
    }

    function transferContract(bool writtenApproval, bool isCompetitor, address payable transferParty) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(writtenApproval && !isCompetitor, "Invalid transfer conditions.");
        transferStatus = true;
        if (msg.sender == partyA.wallet) {
            partyA.wallet = transferParty;
        } else {
            partyB.wallet = transferParty;
        }
        emit transfer_contract();
    }

    function payOnSuccessCandidate(bool recommendCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(recommendCheck, "Recommendation check failed.");
        require(address(this).balance >= recommendFee, "Insufficient contract balance.");
        partyA.wallet.transfer(recommendFee);
        recommendCheck = false;
        emit pay_on_success_candidate();
    }

    function payIncome(uint income) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > nextIncomePayDate, "Payment date not reached.");
        uint payment = (income * payPercentage) / 100;
        require(address(this).balance >= payment, "Insufficient contract balance.");
        partyA.wallet.transfer(payment);
        incomes += income;
        nextIncomePayDate += 30 days;
        emit pay_income();
    }

    function adFeeRequirements(uint adFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > nextAdFeeDate, "Ad fee date not reached.");
        require(adFee > seasonAdThreshold, "Ad fee below threshold.");
        require(address(this).balance >= adFee, "Insufficient contract balance.");
        partyA.wallet.transfer(adFee);
        addTotalFee += adFee;
        nextAdFeeDate += 120 days;
        emit ad_fee_requirements();
    }

    function adFeeViolate() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > endDate, "End date not reached.");
        require(addTotalFee < addTotalDemand, "Ad fee requirement met.");
        violationDate = block.timestamp;
        currentState = State.terminated;
        emit ad_fee_violate();
        emit StateTransition(State.active, State.terminated);
    }

    function auditProvide(bool auditCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= nextIncomePayDate - 30 days + auditPeriod, "Audit period expired.");
        require(auditCheck, "Audit check failed.");
        auditProvideDate = block.timestamp;
        emit audit_provide();
    }
}
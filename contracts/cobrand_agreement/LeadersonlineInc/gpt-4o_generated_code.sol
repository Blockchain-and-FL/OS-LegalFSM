// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {

    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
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
    uint public recommendFee;
    uint public payPercentage;
    uint public nextIncomePayDate;
    uint public nextAdFeeDate;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public violationDate;
    uint public auditProvideDate;
    uint public addTotalFee;
    uint public incomes;
    bool public isRenewed;
    bool public transferStatus;
    address public transferParty;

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

    constructor() {
        partyA = Party("VerticalNet", msg.sender, false);
        partyB = Party("LeadersOnline", address(0), false);
        executionDate = block.timestamp; // Assuming contract deployment as execution date
        endDate = executionDate + 365 days; // 1 year as example
        renewalPeriod = 365 days;
        terminationNoticePeriod = 90 days;
        competingProductsRestriction = true;
        auditRights = true;
        auditPeriod = 12 * 30 days;
        seasonAdThreshold = 1000000;
        addTotalDemand = 10000000;
        recommendFee = 1000;
        payPercentage = 15;
        currentState = State.draft;
    }


    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            nextIncomePayDate = executionDate + 30 days;
            nextAdFeeDate = executionDate + 120 days;
            currentState = State.active;
            emit sign_agreement();
            emit StateTransition(State.draft, State.active);
        }
    }

    function renewAgreement(bool renewApproval) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Only partyA can renew.");
        require(block.timestamp < endDate, "Past end date.");
        require(renewApproval, "Renewal not approved.");
        isRenewed = true;
        endDate += renewalPeriod;
        emit renew_agreement();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "No termination notice.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function breachAdvertisement(bool competitorAdvertisement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(competitorAdvertisement, "No breach detected.");
        violationDate = block.timestamp;
        currentState = State.violated;
        emit breach_advertisement();
        emit StateTransition(State.active, State.violated);
    }

    function transferApproval(bool writtenApproval) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Only partyB can approve transfer.");
        // No further action required, event only
        emit transfer_approval();
    }

    function transferContract(bool writtenApproval, bool isCompetitor, address newTransferParty, bool controlChange) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Only partyA can transfer.");
        require(controlChange, "Control not changed.");
        require(writtenApproval, "Written approval required.");
        require(!isCompetitor, "Competitor not allowed.");
        transferStatus = true;
        transferParty = newTransferParty;
        emit transfer_contract();
    }

    function payOnSuccessCandidate(bool recommendCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Only partyB can pay.");
        require(recommendCheck, "Recommendation check failed.");
        payable(partyA.wallet).transfer(recommendFee);
        recommendCheck = false;
        emit pay_on_success_candidate();
    }

    function payIncome(uint income) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Only partyB can pay.");
        require(block.timestamp > nextIncomePayDate, "Income pay date not reached.");
        uint incomePayment = (income * payPercentage) / 100;
        payable(partyA.wallet).transfer(incomePayment);
        incomes += income;
        nextIncomePayDate += 30 days;
        emit pay_income();
    }

    function adFeeRequirements(uint adFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Only partyB can manage ad fees.");
        require(block.timestamp > nextAdFeeDate, "Ad fee date not reached.");
        require(adFee > seasonAdThreshold, "Ad fee below threshold.");
        addTotalFee += adFee;
        nextAdFeeDate += 120 days;
        emit ad_fee_requirements();
    }

    function adFeeViolate() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Only partyB can violate.");
        require(block.timestamp > endDate, "Valid only after end date.");
        require(addTotalFee < addTotalDemand, "Total demand met.");
        violationDate = block.timestamp;
        currentState = State.terminated;
        emit ad_fee_violate();
        emit StateTransition(State.active, State.terminated);
    }

    function auditProvide(bool auditCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Only partyB can provide audit.");
        require(block.timestamp <= (nextIncomePayDate - 30 days) + auditPeriod, "Audit period passed.");
        require(auditCheck, "Audit failed.");
        auditProvideDate = block.timestamp;
        emit audit_provide();
    }
}
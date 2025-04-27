// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {
    
    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }
    
    Party public partyA = Party("SIGA", payable(0x4B20993Bc481177ec7E8f571ceCaE8A9e22C02db),false);  // Dummy address for illustration
    Party public partyB = Party("MMT", payable(0x4B20993Bc481177ec7E8f571ceCaE8A9e22C02db),false);   // Dummy address for illustration

    uint public executionDate;
    uint public endDate;
    uint public violatedDate;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public promotionFee;
    uint constant effectivePeriod = 5 * 365 days;
    uint constant renewalPeriod = 3 * 365 days;
    uint constant terminationNoticePeriod = 90 days;
    bool public isRenewed = false;
    bool public competingProductsRestriction = true;
    bool public auditRights = true;
    uint constant safetyReportRetentionPeriod = 10 * 365 days;
    uint constant annualSalesThreshold = 1000000;
    uint constant lowerPercentage = 5;  // 5%
    uint constant higherPercentage = 10; // 10%


    enum State { Draft, Active, Terminated, Violated }
    State public currentState = State.Draft;
    
    event StateTransition(State from, State to);
    event SignAgreement();
    event TerminationNotice();
    event TerminateAgreement();
    event RenewAgreement();
    event CompetingProductsViolation();
    event CalculatePromotionFee();
    event AuditProvide();

    // Modifier to ensure the caller is either partyA or partyB
    modifier onlyParties() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Caller is not a party.");
        _;
    }
    
    // Draft: Sign Agreement
    function signAgreement() public onlyParties {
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

    // Active: Terminate with Written Notice
    function terminateWrittenNotice() public onlyParties {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit TerminationNotice();
    }

    // Active: Terminate Agreement
    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not given.");
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    // Active: Renew Agreement
    function renewAgreement() public onlyParties {
        require(currentState == State.Active, "Invalid state transition.");
        require(terminationNoticeDate == 0 && block.timestamp > endDate, "Cannot renew.");
        endDate += renewalPeriod;
        isRenewed = true;
        emit RenewAgreement();
    }

    // Active: Check Competing Products Usage
    function checkCompetingProductsUsage() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(competingProductsRestriction, "No competing products restriction.");
        violatedDate = block.timestamp;
        currentState = State.Violated;
        emit CompetingProductsViolation();
        emit StateTransition(State.Active, State.Violated);
    }

    // Active: Calculate Annual Promotion Fee
    function calculateAnnualPromotionFee(uint annualSalesRevenue) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(annualSalesRevenue > annualSalesThreshold, "Sales revenue below threshold.");
        
        if (annualSalesRevenue > annualSalesThreshold) {
            promotionFee = (annualSalesRevenue * higherPercentage) / 100;
        } else {
            promotionFee = (annualSalesRevenue * lowerPercentage) / 100;
        }
        
        emit CalculatePromotionFee();
    }

    // Active: Audit Provide
    function auditProvide(bool auditCheck) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > endDate + safetyReportRetentionPeriod, "Safety report duration not met.");
        require(auditCheck, "Audit check failed.");
        
        auditProvideDate = block.timestamp;
        emit AuditProvide();
    }
}
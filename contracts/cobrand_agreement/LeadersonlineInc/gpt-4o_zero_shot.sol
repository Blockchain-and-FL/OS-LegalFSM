// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    // Parties
    struct Party {
        string name;
        bool signed;
    }
    Party public partyA = Party("VerticalNet", false);
    Party public partyB = Party("LeadersOnline", false);

    // Dates and Periods
    uint256 public executionDate;
    uint256 public endDate = 955705200 + 365 days; // "2000-03-15" + 365 days
    uint256 public renewalPeriod = 365 days;
    uint256 public terminationNoticePeriod = 90 days;
    uint256 public nextIncomePayDate;
    uint256 public nextAdFeeDate;
    uint256 public terminationDate;
    uint256 public violationDate;
    uint256 public auditProvideDate;

    // Financials
    uint256 public competingProductsRestrictionFee = 1000;
    uint256 public payPercentage = 15;
    uint256 public recommendFee = 1000;
    uint256 public incomes;
    uint256 public adFee;
    uint256 public addTotalFee;
    uint256 public seasonAdThreshold = 1000000;
    uint256 public addTotalDemand = 10000000;

    // State and Flags
    enum State { Draft, Active, Terminated, Violated }
    State public currentState = State.Draft;
    bool public isRenewed;
    bool public transferStatus;
    bool public controlChange = true; // Assuming this based on context

    // Events
    event AgreementSigned(address actor);
    event AgreementRenewed();
    event AgreementTerminated();
    event AgreementViolated();
    event IncomePaid(uint256 amount);
    event AdFeeFulfilled(uint256 amount);
    event AuditProvided();

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == address(uint160(uint256(keccak256(abi.encodePacked(partyA.name))))), "Only Party A can perform this action.");
        _;
    }
    
    modifier onlyPartyB() {
        require(msg.sender == address(uint160(uint256(keccak256(abi.encodePacked(partyB.name))))), "Only Party B can perform this action.");
        _;
    }

    // Transition functions
    function signAgreement() external {
        require(currentState == State.Draft, "Agreement can only be signed in draft state.");
        
        if (msg.sender == address(uint160(uint256(keccak256(abi.encodePacked(partyA.name)))))) {
            partyA.signed = true;
        } else if (msg.sender == address(uint160(uint256(keccak256(abi.encodePacked(partyB.name)))))) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            nextIncomePayDate = executionDate + 30 days;
            nextAdFeeDate = executionDate + 120 days;
            currentState = State.Active;
            emit AgreementSigned(msg.sender);
        }
    }

    function renewAgreement(bool renewApproval) external onlyPartyA {
        require(currentState == State.Active, "Agreement must be active.");
        require(block.timestamp < endDate, "Renewal must be before end date.");
        require(renewApproval, "Renewal requires approval.");
        
        isRenewed = true;
        endDate += renewalPeriod;
        emit AgreementRenewed();
    }

    function terminateAgreement() external {
        require(currentState == State.Active, "Agreement must be active.");
        require(terminationNoticeDate != 0, "Termination notice date must be set.");
        
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit AgreementTerminated();
    }

    function breachAdvertisement(bool competitorAdvertisement) external {
        require(currentState == State.Active, "Agreement must be active.");
        require(competitorAdvertisement, "Breach condition not met.");
        
        violationDate = block.timestamp;
        currentState = State.Violated;
        emit AgreementViolated();
    }

    function transferContract(bool writtenApproval, bool isCompetitor, address transferParty) external onlyPartyA {
        require(currentState == State.Active, "Contract must be active.");
        require(controlChange && !isCompetitor && writtenApproval, "Conditions for transfer not met.");

        transferStatus = true;
        emit AgreementSigned(transferParty);
    }

    function payOnSuccessCandidate(bool recommendCheck) external payable onlyPartyB {
        require(currentState == State.Active, "Agreement must be active.");
        require(recommendCheck, "Recommendation check must be true.");

        payable(address(uint160(uint256(keccak256(abi.encodePacked(partyA.name)))))).transfer(recommendFee);
        emit IncomePaid(recommendFee);
    }

    function payIncome(uint256 income) external payable onlyPartyB {
        require(currentState == State.Active, "Agreement must be active.");
        require(block.timestamp >= nextIncomePayDate, "Income pay date not reached.");

        uint256 payment = (income * payPercentage) / 100;
        payable(address(uint160(uint256(keccak256(abi.encodePacked(partyA.name)))))).transfer(payment);
        incomes += income;
        nextIncomePayDate += 30 days;
        emit IncomePaid(payment);
    }

    function adFeeRequirements(uint256 adFeeInput) external payable onlyPartyB {
        require(currentState == State.Active, "Agreement must be active.");
        require(block.timestamp >= nextAdFeeDate && adFeeInput > seasonAdThreshold, "Ad fee conditions not met.");

        payable(address(uint160(uint256(keccak256(abi.encodePacked(partyA.name)))))).transfer(adFeeInput);
        addTotalFee += adFeeInput;
        nextAdFeeDate += 120 days;
        emit AdFeeFulfilled(adFeeInput);
    }

    function adFeeViolate() external onlyPartyB {
        require(currentState == State.Active, "Agreement must be active.");
        require(block.timestamp >= endDate && addTotalFee < addTotalDemand, "Ad fee violation condition not met.");

        violationDate = block.timestamp;
        currentState = State.Terminated;
        emit AgreementViolated();
    }

    function auditProvide(bool auditCheck) external onlyPartyB {
        require(currentState == State.Active, "Agreement must be active.");
        require(
            block.timestamp <= (nextIncomePayDate - 30 days + 12 * 30 days) && auditCheck,
            "Audit provide conditions not met."
        );

        auditProvideDate = block.timestamp;
        emit AuditProvided();
    }
}

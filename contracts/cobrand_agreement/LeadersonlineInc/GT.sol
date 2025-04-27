// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractAgreement {

    enum State { draft, active, terminated, violated }

    // Define struct for parties
    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public renewalPeriod;
    uint256 public terminationDate;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public violatedDate;

    bool public competingProductsRestriction;
    bool public isRenewed;
    bool public writtenApproval;
    bool public auditRights;
    uint256 public auditProvideDate;
    uint256 public auditPeriod;

    uint256 public seasonAdThreshold;
    uint256 public addTotalFee;
    uint256 public addTotalDemand;
    uint256 public payPercentage; // Using basis points (15% = 1500)
    uint256 public recommendFee;

    uint256[] public incomes;
    address[] public dataOwnership;

    uint256 public nextAdFeeDate;
    uint256 public nextIncomePayDate;

    bool public transferStatus;


    State public currentState;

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
    event make_payment();


    constructor(address payable _partyA, address payable _partyB) {
        partyA.wallet = _partyA;
        partyA.name = "VerticalNet";
        partyB.wallet = _partyB;
        partyB.name = "LeadersOnline";
        endDate = 991948800;
        renewalPeriod = 365 days;
        terminationNoticePeriod = 90 days;
        competingProductsRestriction = true;
        auditRights = true;
        auditPeriod = 12 * 30 days;
        seasonAdThreshold = 1000000;
        addTotalDemand = 10000000;
        payPercentage = 1500; // 15%
        recommendFee = 1000;
        currentState = State.draft;
    }


    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }


    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        } else {
            revert("Unauthorized party.");
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            nextIncomePayDate = executionDate + 30 days;
            nextAdFeeDate = executionDate + 120 days;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();

    }

    function renewAgreement(bool renew_approval) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp < endDate, "Renewal period expired.");

        isRenewed = true;
        endDate = endDate + renewalPeriod;
        emit renew_agreement();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice date not set.");

        terminationDate = block.timestamp;
        dataOwnership.push(partyA.wallet);
        dataOwnership.push(partyB.wallet);
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function breachAdvertisement(bool competitorAdvertisement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(competitorAdvertisement, "No competitor advertisement reported.");

        violatedDate = block.timestamp;
        currentState = State.violated;
        emit breach_advertisement();
        emit StateTransition(State.active, State.violated);

    }

    function transferApproval(bool _writtenApproval) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        writtenApproval = _writtenApproval;
        emit transfer_approval();

    }


    function transferContract(bool _writtenApproval, bool isCompetitor, address payable transferParty) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(writtenApproval == true &&  !isCompetitor, "Transfer conditions not met.");

        transferStatus = true;
        partyA.wallet = transferParty;
        emit transfer_contract();
    }

    function payOnSuccessCandidate(bool recommendCheck) public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(recommendCheck, "Recommendation check failed.");

        safeTransfer(payable(partyA.wallet), recommendFee);
        recommendCheck = false;
        emit pay_on_success_candidate();
    }

    function payIncome(uint256 income) public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > nextIncomePayDate, "Next income payment date not reached.");

        uint256 amountToPay = (income * payPercentage) / 10000; // Calculating using basis points
        safeTransfer(payable(partyA.wallet), amountToPay);
        incomes.push(income);
        nextIncomePayDate = nextIncomePayDate + 30 days;
        emit pay_income();
    }

    function adFeeRequirements(uint256 adFee) public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > nextAdFeeDate && adFee > seasonAdThreshold, "Ad fee requirements not met.");

        safeTransfer(payable(partyA.wallet), adFee);  // Transfer the provided 'adFee'
        addTotalFee += adFee;
        nextAdFeeDate = nextAdFeeDate + 120 days;
        emit ad_fee_requirements();
    }

    function adFeeViolate() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > endDate && addTotalFee < addTotalDemand, "Ad fee violation conditions not met.");

        violatedDate = block.timestamp;
        currentState = State.terminated; // Transition to terminated state
        emit ad_fee_violate();
        emit StateTransition(State.active, State.terminated);

    }

    function auditProvide(bool auditCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        uint256 lastIncomePayDate = nextIncomePayDate - 30 days;
        require(block.timestamp <= lastIncomePayDate + auditPeriod  && auditCheck, "Audit provision conditions not met.");
        auditProvideDate = block.timestamp;
        emit audit_provide();
    }



}
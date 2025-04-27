pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated, completed }
    State public currentState;

    address payable public partyA;
    address payable public partyB;

    bool public partyASigned;
    bool public partyBSigned;

    uint public executionDate;
    uint public endDate;
    uint public renewalPeriod;
    uint public terminationDate;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public violatedDate;

    bool public competingProductsRestriction;
    bool public isRenewed;
    bool public writtenApproval;
    bool public auditRights;
    uint public auditProvideDate;
    uint public auditPeriod;
    uint public seasonAdThreshold;
    uint public addTotalFee;
    uint public addTotalDemand;
    uint public payPercentage;
    uint public recommendFee;
    uint public nextAdFeeDate;
    uint public nextIncomePayDate;
    bool public transferStatus;

    mapping (address => uint) public incomes;
    address[] dataOwnership;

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
    event StateTransition(State, State);

    constructor() {
        partyA = payable(0x5B38Da6a701c568545dCfcB03FcB875f56beddC4);
        partyB = payable(0x5B38Da6a701c568545dCfcB03FcB875f56beddC4);
        partyASigned = false;
        partyBSigned = false;
        executionDate = 946684800; // 2000-03-15
        endDate = 991948800; // 2001-06-15
        renewalPeriod = 365 days;
        terminationDate = 0;
        terminationNoticePeriod = 90 days;
        terminationNoticeDate = 0;
        violatedDate = 0;
        competingProductsRestriction = true;
        isRenewed = false;
        writtenApproval = false;
        auditRights = true;
        auditProvideDate = 0;
        auditPeriod = 12 * 30 days;
        seasonAdThreshold = 1000000;
        addTotalFee = 0;
        addTotalDemand = 10000000;
        payPercentage = 15;
        recommendFee = 1000;
        nextAdFeeDate = 0;
        nextIncomePayDate = 0;
        transferStatus = false;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            nextIncomePayDate = executionDate + 30 days;
            nextAdFeeDate = executionDate + 120 days;
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function renewAgreement(bool renewApproval) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(renewApproval, "Renewal approval is false.");
        require(block.timestamp < endDate, "Renewal period has passed.");
        isRenewed = true;
        endDate += renewalPeriod;
        emit renew_agreement();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice date is not set.");
        terminationDate = block.timestamp;
        dataOwnership.push(partyA);
        dataOwnership.push(partyB);
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function breachAdvertisement(bool competitorAdvertisement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(competitorAdvertisement, "Competitor advertisement is false.");
        violatedDate = block.timestamp;
        currentState = State.violated;
        emit breach_advertisement();
        emit StateTransition(State.active, State.violated);
    }

    function transferApproval(bool writtenApproval) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(writtenApproval, "Written approval is false.");
        // no actions
        emit transfer_approval();
    }

    function transferContract(bool writtenApproval, bool isCompetitor, address transferParty) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(writtenApproval, "Written approval is false.");
        require(!isCompetitor, "Is competitor is true.");
        transferStatus = true;
        partyA = payable(transferParty);
        emit transfer_contract();
    }

    function payOnSuccessCandidate(bool recommendCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(recommendCheck, "Recommend check is false.");
        safeTransfer(payable(partyA), recommendFee);
        recommendCheck = false;
        emit pay_on_success_candidate();
    }

    function payIncome(uint income) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > nextIncomePayDate, "Income payment date has not passed.");
        safeTransfer(payable(partyA), income * payPercentage / 100);
        incomes[msg.sender] += income;
        nextIncomePayDate += 30 days;
        emit pay_income();
    }

    function adFeeRequirements(uint adFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > nextAdFeeDate, "Ad fee date has not passed.");
        require(adFee > seasonAdThreshold, "Ad fee is below threshold.");
        safeTransfer(payable(partyA), adFee);
        addTotalFee += adFee;
        nextAdFeeDate += 120 days;
        emit ad_fee_requirements();
    }

    function adFeeViolate() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > endDate, "End date has not passed.");
        require(addTotalFee < addTotalDemand, "Ad fee demand is met.");
        violatedDate = block.timestamp;
        currentState = State.violated;
        emit ad_fee_violate();
        emit StateTransition(State.active, State.violated);
    }

    function auditProvide(bool auditCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > nextIncomePayDate - 30 days, "Audit provide date has not passed.");
        require(auditCheck, "Audit check is false.");
        auditProvideDate = block.timestamp;
        emit audit_provide();
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        recipient.transfer(amount);
    }
}

pragma solidity ^0.8.0;

contract Agreement {
    // Contract initialization
    address public partyA;
    address public partyB;
    bool public partyASigned;
    bool public partyBSigned;
    uint public executionDate;
    uint public endDate;
    uint public renewalPeriod;
    uint public terminationDate;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public violationDate;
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
    uint public incomes;

    // Events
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

    // Enum for states
    enum State { draft, active, terminated, violated }
    State public currentState;

    // Modifier to restrict access to either party
    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        _;
    }

    // Modifier to restrict access to partyA
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Unauthorized party.");
        _;
    }

    // Modifier to restrict access to partyB
    modifier onlyPartyB() {
        require(msg.sender == partyB, "Unauthorized party.");
        _;
    }

    // Constructor
    constructor() {
        partyA = payable(address(keccak256("VerticalNet")));
        partyB = payable(address(keccak256("LeadersOnline")));
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        endDate = uint(keccak256("2001-06-15"));
        renewalPeriod = 365 days;
        terminationDate = 0;
        terminationNoticePeriod = 90 days;
        terminationNoticeDate = 0;
        violationDate = 0;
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
        incomes = 0;
        currentState = State.draft;
    }

    // Function to sign agreement
    function signAgreement() public onlyEitherParty {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            nextIncomePayDate = executionDate + 30 days;
            nextAdFeeDate = executionDate + 120 days;
            currentState = State.active;
        }
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    // Function to renew agreement
    function renewAgreement(bool renewApproval) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate, "Renewal period has passed.");
        require(renewApproval, "Renewal approval is false.");
        isRenewed = true;
        endDate += renewalPeriod;
        emit renew_agreement();
        emit StateTransition(State.active, State.active);
    }

    // Function to terminate agreement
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

    // Function to breach advertisement
    function breachAdvertisement(bool competitorAdvertisement) public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(competitorAdvertisement, "Competitor advertisement is false.");
        violationDate = block.timestamp;
        currentState = State.violated;
        emit breach_advertisement();
        emit StateTransition(State.active, State.violated);
    }

    // Function to transfer approval
    function transferApproval(bool writtenApproval) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(writtenApproval, "Written approval is false.");
        // No actions
        emit transfer_approval();
        emit StateTransition(State.active, State.active);
    }

    // Function to transfer contract
    function transferContract(bool writtenApproval, bool isCompetitor, address transferParty) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(writtenApproval, "Written approval is false.");
        require(!isCompetitor, "Transfer party is a competitor.");
        transferStatus = true;
        // Update actor
        partyA = transferParty;
        emit transfer_contract();
        emit StateTransition(State.active, State.active);
    }

    // Function to pay on success candidate
    function payOnSuccessCandidate(bool recommendCheck) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(recommendCheck, "Recommend check is false.");
        safeTransfer(payable(partyA), recommendFee);
        recommendCheck = false;
        emit pay_on_success_candidate();
        emit StateTransition(State.active, State.active);
    }

    // Function to pay income
    function payIncome(uint income) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > nextIncomePayDate, "Income payment date has not passed.");
        uint amount = income * payPercentage / 100;
        safeTransfer(payable(partyA), amount);
        incomes += income;
        nextIncomePayDate += 30 days;
        emit pay_income();
        emit StateTransition(State.active, State.active);
    }

    // Function to meet ad fee requirements
    function meetAdFeeRequirements(uint adFee) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > nextAdFeeDate, "Ad fee payment date has not passed.");
        require(adFee > seasonAdThreshold, "Ad fee is below threshold.");
        safeTransfer(payable(partyA), adFee);
        addTotalFee += adFee;
        nextAdFeeDate += 120 days;
        emit ad_fee_requirements();
        emit StateTransition(State.active, State.active);
    }

    // Function to violate ad fee
    function violateAdFee() public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate, "End date has not passed.");
        require(addTotalFee < addTotalDemand, "Ad fee target has been met.");
        violationDate = block.timestamp;
        currentState = State.terminated;
        emit ad_fee_violate();
        emit StateTransition(State.active, State.terminated);
    }

    // Function to provide audit
    function provideAudit(bool auditCheck) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > nextIncomePayDate - 30 days, "Audit period has not started.");
        require(block.timestamp < nextIncomePayDate, "Audit period has ended.");
        require(auditCheck, "Audit check is false.");
        auditProvideDate = block.timestamp;
        emit audit_provide();
        emit StateTransition(State.active, State.active);
    }

    // Safe transfer function
    function safeTransfer(address payable recipient, uint amount) internal {
        recipient.transfer(amount);
    }
}

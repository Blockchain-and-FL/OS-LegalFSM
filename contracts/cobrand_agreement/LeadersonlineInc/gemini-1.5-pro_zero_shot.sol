pragma solidity ^0.8.0;

contract Agreement {

    struct Party {
        string name;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    uint256 public executionDate;
    uint256 public endDate;
    uint256 public renewalPeriod;
    uint256 public terminationNoticePeriod;
    bool public competingProductsRestriction;
    bool public auditRights;
    uint256 public auditPeriod;
    uint256 public seasonAdThreshold;
    uint256 public addTotalDemand;
    uint256 public payPercentage;
    uint256 public recommendFee;

    uint256 public nextIncomePayDate;
    uint256 public nextAdFeeDate;
    bool public isRenewed;
    uint256 public terminationDate;
    mapping(address => bool) public dataOwnership;
    uint256 public violationDate;
    bool public transferStatus;
    bool public recommendCheck;
    uint256[] public incomes;
    uint256 public addTotalFee;
    uint256 public auditProvideDate;
    uint256 public terminationNoticeDate;


    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    constructor() {
        partyA.name = "VerticalNet";
        partyB.name = "LeadersOnline";
        endDate = 1084857600; //"2001-06-15" timestamp. Be careful: using a fixed timestamp for testing is often problematic for production
        renewalPeriod = 31536000; // 365 days in seconds
        terminationNoticePeriod = 7776000; // 90 days in seconds
        competingProductsRestriction = true;
        auditRights = true;
        auditPeriod = 2592000; // 30*12 days in seconds
        seasonAdThreshold = 1000000;
        addTotalDemand = 10000000;
        payPercentage = 15; // Representing 15%
        recommendFee = 1000;
        currentState = State.Draft;
    }


    modifier onlyPartyA() {
        require(msg.sender == address(this), "Only partyA can call this function."); // Placeholder.  Real-world would involve address verification.
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender != address(this), "Only partyB can call this function."); // Placeholder. Real-world would involve address verification.
        _;
    }


    function signAgreement() external {
        require(currentState == State.Draft, "Agreement is not in draft state.");

        if (msg.sender == address(this)){ // Placeholder address check for Party A
            partyA.signed = true;
        } else { // Placeholder address check for party B
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            nextIncomePayDate = executionDate + 30 days;
            nextAdFeeDate = executionDate + 120 days;
            currentState = State.Active;
        }
    }

    function renewAgreement(bool renew_approval) external onlyPartyA {
        require(currentState == State.Active, "Agreement is not in active state.");
        require(block.timestamp < endDate, "Agreement has already ended.");
        require(renew_approval, "Renewal not approved.");

        isRenewed = true;
        endDate = endDate + renewalPeriod;
    }

    function terminateAgreement() external {
        require(currentState == State.Active, "Agreement is not in active state.");
        require(terminationNoticeDate != 0, "Termination notice date not set.");

        terminationDate = block.timestamp;
        dataOwnership[address(this)] = true; // Placeholder for PartyA.  Real contract needs address handling
        dataOwnership[msg.sender] = true;  // Placeholder for adding PartyB (or potentially other parties).
        currentState = State.Terminated;
    }


    function breachAdvertisement(bool competitorAdvertisement) external {
        require(currentState == State.Active, "Agreement is not in active state.");
        require(competitorAdvertisement, "No competitor advertisement reported.");

        violationDate = block.timestamp;
        currentState = State.Violated;

    }

    function transferApproval(bool writtenApproval) external onlyPartyB {
        require(currentState == State.Active, "Agreement is not in active state.");
        // Placeholder function, no actions specified in FSM.
    }

    function transferContract(bool writtenApproval, bool isCompetitor, address transferParty) external onlyPartyA {
        require(currentState == State.Active, "Agreement is not in active state.");
        // Requires controlChange to be true. This variable is not defined in the FSM, hence skipped
        require(!isCompetitor, "Transfer party cannot be a competitor.");
        require(writtenApproval, "Written approval required for transfer.");

        transferStatus = true;
         // Placeholder.  Actor update needs clearer definition in real contract
    }


    function payOnSuccessCandidate(bool recommendCheck_) external onlyPartyB{
        require(currentState == State.Active, "Agreement is not in active state.");
        require(recommendCheck_, "Recommendation check failed.");

        // Placeholder for transfer.  Real contract needs payable and actual transfer logic
        // payable(partyA).transfer(recommendFee);   
        recommendCheck = false;
    }


      function payIncome(uint256 income) external onlyPartyB {
        require(currentState == State.Active, "Agreement is not in active state.");
        require(block.timestamp > nextIncomePayDate, "Next income payment date not reached.");

        // Placeholder for transfer  payable(partyA).transfer((income * payPercentage) / 100);
        incomes.push(income);
        nextIncomePayDate = nextIncomePayDate + 30 days;
    }

    function adFeeRequirements(uint256 adFee) external onlyPartyB {
        require(currentState == State.Active, "Agreement is not in active state.");
        require(block.timestamp > nextAdFeeDate, "Next ad fee date not reached.");
        require(adFee > seasonAdThreshold, "Ad fee does not meet seasonal threshold.");

        // Placeholder for transfer payable(partyA).transfer(income); // income assumed to be adFee in this case.
        addTotalFee += adFee; // or income or whatever was actually transferred
        nextAdFeeDate = nextAdFeeDate + 120 days;
    }

    function adFeeViolate() external onlyPartyB {
        require(currentState == State.Active, "Agreement is not in active state.");
        require(block.timestamp > endDate, "Agreement has not ended.");
        require(addTotalFee < addTotalDemand, "Ad fee total meets the demand.");

        violationDate = block.timestamp;
        currentState = State.Violated;

    }


    function auditProvide(bool auditCheck) external onlyPartyB{
        require(currentState == State.Active, "Agreement is not in active state.");
        // require(block.timestamp < (nextIncomePayDate - 30 days) + auditPeriod , "Outside audit period.");  Assuming this is the intended within
       // require(block.timestamp > nextIncomePayDate - 30 days, "Outside audit period - BEFORE");
        require(auditCheck, "Audit check failed.");

        auditProvideDate = block.timestamp;

    }

}
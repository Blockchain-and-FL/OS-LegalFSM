pragma solidity ^0.8.0;

enum State { draft, active, terminated, violated }

contract Agreement {

    address payable public partyA;
    address payable public partyB;
    string public partyAName;
    string public partyBName;
    uint256 public executionDate;
    uint256 public endDate;
    uint256 public renewalPeriod;
    uint256 public terminationNoticePeriod;
    bool public competingProductsRestriction;
    bool public auditRights;
    uint256 public auditPeriod;
    uint256 public seasonAdThreshold;
    uint256 public addTotalDemand;
    uint256 public payPercentage; // Represented as a whole number (e.g., 15 for 15%)
    uint256 public recommendFee;

    bool public partyASigned;
    bool public partyBSigned;
    uint256 public nextIncomePayDate;
    uint256 public nextAdFeeDate;
    bool public isRenewed;
    uint256 public terminationDate;
    uint256 public violationDate;
    uint256 public auditProvideDate;

    mapping(address => bool) public dataOwnership;
    bool public controlChange; // Add controlChange state variable
    bool public transferStatus;
    address public transferParty;
    uint256 public income;
    bool public recommendCheck;
    uint256[] incomes;


    uint256 public addTotalFee;

    State public currentState;

    event StateTransition(State from, State to);
    event sign_agreement();
    event renew_agreement();
    event terminate_agreement();
    event breach_advertisement();
    event transfer_approval();
    event transfer_contract();
    event pay_income();
    event ad_fee_requirements();
    event ad_fee_violate();
    event pay_on_success_candidate();
    event audit_provide();
    event make_payment();

    constructor(address payable _partyA, address payable _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        partyAName = "VerticalNet";
        partyBName = "LeadersOnline";
        executionDate = 0; //2000-03-15; Needs to be a timestamp
        endDate = 0; // "2001-06-15"; Needs to be a timestamp
        renewalPeriod = 365 days;
        terminationNoticePeriod = 90 days;
        competingProductsRestriction = true;
        auditRights = true;
        auditPeriod = 12 * 30 days;
        seasonAdThreshold = 1000000;
        addTotalDemand = 10000000;
        payPercentage = 15; //  15%
        recommendFee = 1000;

        currentState = State.draft;


    }


    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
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
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }

        emit sign_agreement();
    }

    function renewAgreement(bool renew_approval) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp < endDate , "Agreement expired.");
        require(renew_approval,  "Renewal not approved" );


        isRenewed = true;
        endDate = endDate + renewalPeriod;


        emit renew_agreement();
    }
  
    function terminateAgreement() public {
         require(currentState == State.active, "Invalid state transition.");
        // require(terminationNoticeDate != 0, "Termination notice date not set.");  //Assuming this variable exists 
        // Note: terminationNoticeDate was NOT part of the original FSM definition; 

        terminationDate = block.timestamp;
        dataOwnership[partyA] = true;
        dataOwnership[partyB] = true;

         currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit terminate_agreement();
    }

    function breachAdvertisement(bool competitorAdvertisement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(competitorAdvertisement, "No competitor advertisement reported.");

        violationDate = block.timestamp;
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit breach_advertisement();
    }

    function transferApproval(bool writtenApproval) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");


        emit transfer_approval();
    }

    function transferContract(bool writtenApproval, bool isCompetitor, address _transferParty) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(controlChange , "Control Change not initiated.");
        require(!isCompetitor, "Transfer party is a competitor.");
        require(writtenApproval, "Written approval not provided.");


      transferStatus = true;
        transferParty = _transferParty;


        emit transfer_contract();
    }

    function payOnSuccessCandidate(bool recommendCheckInput) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(recommendCheckInput, "Recommendation check failed.");

        safeTransfer(partyA, recommendFee);
       recommendCheck = false;

        emit pay_on_success_candidate();
    }

 function payIncome(uint256 _income) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > nextIncomePayDate, "Next income payment date not reached.");

        uint256 amountToPay = (_income * payPercentage) / 100;
        safeTransfer(partyA, amountToPay);
        incomes.push(_income);
        nextIncomePayDate = nextIncomePayDate + 30 days;

        emit pay_income();
    }

    function adFeeRequirements(uint256 adFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > nextAdFeeDate, "Next ad fee date not reached.");
        require(adFee > seasonAdThreshold, "Ad fee below threshold.");


        safeTransfer(partyA, income);
        addTotalFee = addTotalFee + adFee;


        nextAdFeeDate = nextAdFeeDate + 120 days;
        emit ad_fee_requirements();
    }

    function adFeeViolate() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > endDate , "Agreement not ended yet.");
        require(addTotalFee < addTotalDemand,  "Ad fee total demand met." );


        violationDate = block.timestamp;
           currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);

        emit ad_fee_violate();
    }


    function auditProvide(bool auditCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= (nextIncomePayDate - 30 days) + auditPeriod , "Audit period passed.");
        require( auditCheck , "Audit check failed");

        auditProvideDate = block.timestamp;

        emit audit_provide();
    }




}
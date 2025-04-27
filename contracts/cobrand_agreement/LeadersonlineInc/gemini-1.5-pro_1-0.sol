pragma solidity ^0.8.0;

enum State { draft, active, terminated, violated }

struct Party {
    string name;
    address payable wallet;
    bool signed;
}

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
event StateTransition(State from, State to);
event make_payment();


contract ContractAgreement {
    Party public partyA;
    Party public partyB;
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
    uint public payPercentage; // Using integers, assuming percentage is multiplied by 100 (e.g., 15% = 15)
    uint public recommendFee;
    uint public nextAdFeeDate;
    uint public nextIncomePayDate;
    bool public transferStatus;
    State public currentState;

    uint[] incomes;
    address[] dataOwnership;



    constructor(address payable _partyA, address payable _partyB) {
        partyA.name = "VerticalNet";
        partyB.name = "LeadersOnline";
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
        partyA.signed = false;
        partyB.signed = false;
        executionDate = 0; // Equivalent to "2000-03-15" after conversion in sign_agreement
        endDate = 1 * 365 * 24 * 60 * 60 + executionDate; // Equivalent to "2001-06-15" after executionDate is set. + executionDate
        renewalPeriod = 365 days;
        terminationDate = 0; //  null
        terminationNoticePeriod = 90 days;
        terminationNoticeDate = 0; // null
        violatedDate = 0; // null
        competingProductsRestriction = true;
        isRenewed = false;
        writtenApproval = false;
        auditRights = true;
        auditProvideDate = 0; // null
        auditPeriod = 12 * 30 days;
        seasonAdThreshold = 1000000;
        addTotalFee = 0;
        addTotalDemand = 10000000;

        payPercentage = 15;
        recommendFee = 1000;
        nextAdFeeDate = 0; // null
        nextIncomePayDate = 0; //  null
        transferStatus = false;


        currentState = State.draft;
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
            executionDate = block.timestamp; // Setting the execution date
              endDate = 1 * 365 * 24 * 60 * 60 + executionDate;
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
        require(block.timestamp < endDate, "Agreement already ended."); // Guard: before <endDate>
        require(renew_approval, "Renewal not approved.");  //Guard

        isRenewed = true;
        endDate = endDate + renewalPeriod;
         emit renew_agreement();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice date not set."); // Guard

        terminationDate = block.timestamp;
        dataOwnership.push(partyA.wallet);
        dataOwnership.push(partyB.wallet);
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function breachAdvertisement(bool competitorAdvertisement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(competitorAdvertisement, "No competitor advertisement reported."); // Guard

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
      // Assuming controlChange is always true for this example as it's not defined in the FSM
       require( _writtenApproval, "writtenApproval is required."); // Guard
      require(!isCompetitor,"isCompetitor needs to be false."); // Guard
      require(writtenApproval, "writtenApproval needs to be true.");
      transferStatus =  true;
        // In Solidity, you cannot change msg.sender.  This approximates desired behaviour.
       partyA.wallet = transferParty;
      emit transfer_contract();
   }


    function payOnSuccessCandidate(bool recommendCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(recommendCheck, "Recommendation check failed.");  // Guard         
       safeTransfer(partyA.wallet, recommendFee);
        // Update state variable
           emit pay_on_success_candidate();


    }


        function safeTransfer(address payable _to, uint256 _amount) internal {  // Added a helper function for ETH transfer

            (bool success, ) = _to.call{value: _amount}("");
            require(success, "Transfer failed.");
        }

    function payIncome(uint income) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > nextIncomePayDate, "Next income payment date not reached."); // Guard


       safeTransfer(partyA.wallet, (income * payPercentage) / 100); // Using integer percentage ( * 100)
        incomes.push(income);

        nextIncomePayDate = nextIncomePayDate + 30 days;
        emit pay_income();

    }

    function adFeeRequirements(uint adFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > nextAdFeeDate, "Not reached the next ad fee date"); //Guard.
        require(adFee > seasonAdThreshold, "Ad fee is below the seasonal threshold."); //Guard


       safeTransfer(partyA.wallet, adFee);
        addTotalFee += adFee;
        nextAdFeeDate = nextAdFeeDate + 120 days;
        emit ad_fee_requirements();


    }

    function adFeeViolate() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > endDate && addTotalFee < addTotalDemand, "Conditions for violation not met.");// Guard

        violatedDate = block.timestamp;
        currentState = State.terminated;
        emit ad_fee_violate();
                emit StateTransition(State.active, State.terminated);

    }

    function auditProvide(bool auditCheck) public {
      require(currentState == State.active, "Invalid state transition.");
      require(msg.sender == partyB.wallet, "Unauthorized party.");
      require(block.timestamp <= nextIncomePayDate - 30 days + auditPeriod && block.timestamp >= nextIncomePayDate -30 days,"Not within the audit period.");//Guard.
      require(auditCheck,"auditCheck is needed.");//Guard.
      auditProvideDate = block.timestamp;
         emit audit_provide();

    }


}
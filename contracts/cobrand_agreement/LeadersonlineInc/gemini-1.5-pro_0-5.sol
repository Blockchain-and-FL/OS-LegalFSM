pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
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
    uint256 public payPercentage; // Represented as basis points (e.g., 15% = 1500)
    uint256 public recommendFee;

    uint256 public nextAdFeeDate;
    uint256 public nextIncomePayDate;
    bool public transferStatus;

    // Additional state variable to track incomes
    uint256[] public incomes;
    // Data ownership, not fully specified in the FSM, but added for completeness
    address[] public dataOwnership;


    constructor(address payable _partyA, address payable _partyB) {
        partyA.name = "VerticalNet";
        partyB.name = "LeadersOnline";
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
        endDate = timestampToDate(2001, 6, 15);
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
    event make_payment(); // Placeholder event


    function timestampToDate(uint16 year, uint8 month, uint8 day) internal pure returns (uint256 timestamp) {
        return uint256(keccak256(abi.encodePacked(year, month, day))); // Placeholder, replace with actual date conversion if needed.
    }

    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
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
        require(block.timestamp < endDate, "Agreement already ended.");
        require(renew_approval, "Renewal not approved.");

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
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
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
        // controlChange condition is missing in the contract definition. Assuming it's true for now.
        require(isCompetitor == false && _writtenApproval == true, "Transfer conditions not met.");

        transferStatus = true;
        partyA.wallet = transferParty; // Updating the actor
        emit transfer_contract();
    }


    function payOnSuccessCandidate(bool recommendCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(recommendCheck, "Recommendation check failed.");

        safeTransfer(partyA.wallet, recommendFee);
        // recommendCheck = false;  Cannot directly modify input parameter. Consider returning a value or using a separate state variable.
        emit pay_on_success_candidate();
    }

    function payIncome(uint256 income) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > nextIncomePayDate, "Next income payment date not reached.");

        uint256 amountToPay = (income * payPercentage) / 10000; // Calculating percentage using basis points
        safeTransfer(partyA.wallet, amountToPay);
        incomes.push(income);
        nextIncomePayDate = nextIncomePayDate + 30 days;
        emit pay_income();
    }


    function adFeeRequirements(uint256 adFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > nextAdFeeDate && adFee > seasonAdThreshold, "Ad fee requirements not met.");

        safeTransfer(partyA.wallet, adFee); // Assuming 'income' in the FSM description refers to 'adFee'
        addTotalFee += adFee;
        nextAdFeeDate = nextAdFeeDate + 120 days;
        emit ad_fee_requirements();
    }


    function adFeeViolate() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > endDate && addTotalFee < addTotalDemand, "Ad fee violation conditions not met.");

        violatedDate = block.timestamp;
        currentState = State.terminated;  // Transition to terminated state
        emit ad_fee_violate();
        emit StateTransition(State.active, State.terminated);

    }

    function auditProvide(bool auditCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= (nextIncomePayDate - 30 days) + auditPeriod && auditCheck == true, "Audit provide conditions not met.");

        auditProvideDate = block.timestamp;
        emit audit_provide();
    }



    function setTerminationNoticeDate(uint256 _terminationNoticeDate) public {
        terminationNoticeDate = _terminationNoticeDate;
    }


}
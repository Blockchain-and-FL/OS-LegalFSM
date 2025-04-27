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
    uint256 public effectivePeriod;
    uint256 public renewalPeriod;
    uint256 public terminationDate;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public violatedDate;
    bool public competingProductsRestriction;
    bool public isRenewed;
    bool public auditRights;
    uint256 public auditProvideDate;
    string public patentOwnership;
    uint256 public safetyReportRetentionPeriod;
    uint256 public annualSalesThreshold;
    uint256 public lowerPercentage;
    uint256 public higherPercentage;
    uint256 public promotionFee;


    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA.name = "SIGA";
        partyB.name = "MMT";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        effectivePeriod = 5 * 365 days;
        renewalPeriod = 3 * 365 days;
        terminationNoticePeriod = 90 days;
        competingProductsRestriction = true;
        auditRights = true;
        patentOwnership = partyA.name;
        safetyReportRetentionPeriod = 10 * 365 days;
        annualSalesThreshold = 1000000;
        lowerPercentage = 5 * 100; // Percentage represented as a larger integer, 5% is 500
        higherPercentage = 10 * 100; // 10% is 1000

        currentState = State.draft;
    }


    event sign_agreement();
    event terminate_written_notice();
    event terminate_agreement();
    event renew_agreement();
    event check_competing_products_usage();
    event calculate_annual_promotion_fee();
    event audit_provide();
    event StateTransition(State from, State to);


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
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }


    function terminateWrittenNotice() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late for termination notice.");

        terminationNoticeDate = block.timestamp;
        emit terminate_written_notice();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not given.");


        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }


    function renewAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(terminationNoticeDate == 0, "Termination notice exists.");
        require(block.timestamp > endDate, "Agreement not yet expired.");


        endDate = endDate + renewalPeriod;
        isRenewed = true;

        emit renew_agreement();

    }


    function checkCompetingProductsUsage() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(competingProductsRestriction, "No competing product restriction exists.");


        violatedDate = block.timestamp;
        currentState = State.violated;

        emit check_competing_products_usage();
        emit StateTransition(State.active, State.violated);

    }


    function calculateAnnualPromotionFee(uint256 annualSalesRevenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(annualSalesRevenue > annualSalesThreshold, "Sales below threshold.");

        if (annualSalesRevenue > annualSalesThreshold) {
            promotionFee = (annualSalesRevenue * higherPercentage) / 10000; // Correcting percentage calculation (5% becomes 5/100 = 500/10000)
        } else {
            promotionFee = (annualSalesRevenue * lowerPercentage) / 10000;
        }
        emit calculate_annual_promotion_fee();
    }


    function auditProvide(bool auditCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > endDate + safetyReportRetentionPeriod, "Retention period not passed.");
        require(auditCheck, "Audit check failed.");


        auditProvideDate = block.timestamp;


        emit audit_provide();
    }




    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}
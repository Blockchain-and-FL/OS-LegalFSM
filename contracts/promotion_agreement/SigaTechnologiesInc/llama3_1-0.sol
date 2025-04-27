pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated, completed }

    address payable public partyA;
    address payable public partyB;
    bool public partyASigned;
    bool public partyBSigned;
    uint public executionDate;
    uint public endDate;
    uint public terminationDate;
    uint public terminationNoticeDate;
    uint public violatedDate;
    bool public competingProductsRestriction;
    bool public isRenewed;
    bool public auditRights;
    uint public auditProvideDate;
    address public patentOwnership;
    uint public safetyReportRetentionPeriod;
    uint public annualSalesThreshold;
    uint public lowerPercentage;
    uint public higherPercentage;
    uint public promotionFee;

    event sign_agreement(address indexed party);
    event terminate_written_notice();
    event terminate_agreement();
    event renew_agreement();
    event check_competing_products_usage();
    event calculate_annual_promotion_fee(uint promotionFee);
    event audit_provide();
    event StateTransition(State from, State to);

    constructor() {
        partyA = payable(address(uint160(uint256(keccak256(abi.encodePacked("SIGA"))))));
        partyB = payable(address(uint160(uint256(keccak256(abi.encodePacked("MMT"))))));
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        endDate = 0;
        terminationDate = 0;
        terminationNoticeDate = 0;
        violatedDate = 0;
        competingProductsRestriction = true;
        isRenewed = false;
        auditRights = true;
        auditProvideDate = 0;
        patentOwnership = partyA;
        safetyReportRetentionPeriod = 10 * 365 days;
        annualSalesThreshold = 1000000;
        lowerPercentage = 5;
        higherPercentage = 10;
        promotionFee = 0;
        currentState = State.draft;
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
            endDate = executionDate + 5 * 365 days;
        }
        currentState = State.active;
        emit sign_agreement(msg.sender);
        emit StateTransition(State.draft, State.active);
    }

    function terminateWrittenNotice() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= endDate - 90 days, "Termination notice period has passed.");
        terminationNoticeDate = block.timestamp;
        emit terminate_written_notice();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice has not been given.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function renewAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate == 0, "Termination notice has been given.");
        require(block.timestamp >= endDate, "Renewal period has not started.");
        endDate += 3 * 365 days;
        isRenewed = true;
        emit renew_agreement();
    }

    function checkCompetingProductsUsage(bool competingProductsRestriction) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(competingProductsRestriction, "Competing products restriction is not true.");
        violatedDate = block.timestamp;
        currentState = State.violated;
        emit check_competing_products_usage();
        emit StateTransition(State.active, State.violated);
    }

    function calculateAnnualPromotionFee(uint annualSalesRevenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(annualSalesRevenue > annualSalesThreshold, "Annual sales revenue is below threshold.");
        if (annualSalesRevenue > annualSalesThreshold) {
            promotionFee = annualSalesRevenue * higherPercentage / 100;
        } else {
            promotionFee = annualSalesRevenue * lowerPercentage / 100;
        }
        emit calculate_annual_promotion_fee(promotionFee);
    }

    function auditProvide(bool auditCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= endDate + safetyReportRetentionPeriod, "Audit provide period has not started.");
        require(auditCheck, "Audit check is not true.");
        auditProvideDate = block.timestamp;
        emit audit_provide();
    }
}

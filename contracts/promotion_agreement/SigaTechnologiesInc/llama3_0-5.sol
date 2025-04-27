pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated, completed }
    State public currentState;

    address public partyA;
    address public partyB;

    bool public partyASigned;
    bool public partyBSigned;

    uint public executionDate;
    uint public endDate;
    uint public terminationDate;
    uint public terminationNoticeDate;
    uint public violatedDate;
    uint public auditProvideDate;

    bool public isRenewed;
    bool public competingProductsRestriction;
    bool public auditRights;

    uint public annualSalesThreshold;
    uint public lowerPercentage;
    uint public higherPercentage;
    uint public promotionFee;

    uint public safetyReportRetentionPeriod;

    constructor() {
        partyA = payable(address(uint160(uint256(keccak256(abi.encodePacked("SIGA"))))));
        partyB = payable(address(uint160(uint256(keccak256(abi.encodePacked("MMT"))))));
        currentState = State.draft;
        partyASigned = false;
        partyBSigned = false;
        isRenewed = false;
        competingProductsRestriction = true;
        auditRights = true;
        annualSalesThreshold = 1000000;
        lowerPercentage = 5;
        higherPercentage = 10;
        promotionFee = 0;
        safetyReportRetentionPeriod = 10 * 365 days;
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
        emit sign_agreement();
        if (partyASigned && partyBSigned) {
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
    }

    function terminateWrittenNotice() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= endDate - 90 days, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit terminate_written_notice();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice date is not set.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function renewAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(terminationNoticeDate == 0, "Termination notice date is set.");
        require(block.timestamp >= endDate, "Renewal period not reached.");
        endDate += 3 * 365 days;
        isRenewed = true;
        emit renew_agreement();
    }

    function checkCompetingProductsUsage(bool competingProductsRestrictionInput) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(competingProductsRestrictionInput, "Competing products restriction is false.");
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
        emit calculate_annual_promotion_fee();
    }

    function auditProvide(bool auditCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= endDate + safetyReportRetentionPeriod, "Audit provide period not reached.");
        require(auditCheck, "Audit check is false.");
        auditProvideDate = block.timestamp;
        emit audit_provide();
    }
}

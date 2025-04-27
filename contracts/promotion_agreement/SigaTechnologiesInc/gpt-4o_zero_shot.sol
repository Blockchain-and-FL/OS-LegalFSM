// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract LegalContractFSM {
    
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;
    
    struct Party {
        string name;
        bool signed;
    }
    
    Party public partyA;
    Party public partyB;
    
    uint256 public executionDate;
    uint256 public effectivePeriod = 5 * 365 days;
    uint256 public renewalPeriod = 3 * 365 days;
    uint256 public endDate;
    uint256 public terminationDate;
    uint256 public terminationNoticePeriod = 90 days;
    uint256 public terminationNoticeDate;
    uint256 public violatedDate;
    bool public competingProductsRestriction = true;
    bool public isRenewed = false;
    bool public auditRights = true;
    uint256 public auditProvideDate;
    string public patentOwnership;
    uint256 public safetyReportRetentionPeriod = 10 * 365 days;
    uint256 public annualSalesThreshold = 1000000;
    uint256 public lowerPercentage = 5;
    uint256 public higherPercentage = 10;
    uint256 public promotionFee;
    
    event AgreementSigned();
    event AgreementTerminated();
    event AgreementRenewed();
    event ViolationRecorded();
    event PromotionFeeCalculated(uint256 promotionFee);
    event AuditProvided();

    modifier onlyBy(string memory partyName) {
        require(keccak256(abi.encodePacked(partyA.name)) == keccak256(abi.encodePacked(partyName)) || 
                keccak256(abi.encodePacked(partyB.name)) == keccak256(abi.encodePacked(partyName)), 
                "Unauthorized actor");
        _;
    }
    
    modifier inState(State state) {
        require(currentState == state, "Invalid state");
        _;
    }

    constructor() {
        partyA = Party("SIGA", false);
        partyB = Party("MMT", false);
        patentOwnership = partyA.name;
        currentState = State.Draft;
    }

    function signAgreement(string memory actor) public inState(State.Draft) onlyBy(actor) {
        if (keccak256(abi.encodePacked(actor)) == keccak256(abi.encodePacked(partyA.name))) {
            partyA.signed = true;
        } else if (keccak256(abi.encodePacked(actor)) == keccak256(abi.encodePacked(partyB.name))) {
            partyB.signed = true;
        }
        
        if (partyA.signed && partyB.signed) {
            currentState = State.Active;
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            emit AgreementSigned();
        }
    }

    function terminateWrittenNotice(string memory actor) public inState(State.Active) onlyBy(actor) {
        require(block.timestamp <= endDate - terminationNoticePeriod, "Notice period exceeded");
        terminationNoticeDate = block.timestamp;
    }
    
    function terminateAgreement() public inState(State.Active) {
        require(terminationNoticeDate != 0, "No termination notice given");
        currentState = State.Terminated;
        terminationDate = block.timestamp;
        emit AgreementTerminated();
    }

    function renewAgreement() public inState(State.Active) {
        require(terminationNoticeDate == 0 && block.timestamp > endDate, "Cannot renew");
        endDate += renewalPeriod;
        isRenewed = true;
        emit AgreementRenewed();
    }

    function checkCompetingProductsUsage() public inState(State.Active) onlyBy(partyB.name) {
        require(competingProductsRestriction, "No competing product restriction");
        currentState = State.Violated;
        violatedDate = block.timestamp;
        emit ViolationRecorded();
    }
    
    function calculateAnnualPromotionFee(uint256 annualSalesRevenue) public inState(State.Active) onlyBy(partyB.name) {
        require(annualSalesRevenue > annualSalesThreshold, "Sales revenue below threshold");
        if (annualSalesRevenue > annualSalesThreshold) {
            promotionFee = (annualSalesRevenue * higherPercentage) / 100;
        } else {
            promotionFee = (annualSalesRevenue * lowerPercentage) / 100;
        }
        emit PromotionFeeCalculated(promotionFee);
    }

    function auditProvide(bool auditCheck) public inState(State.Active) onlyBy(partyB.name) {
        require(block.timestamp > endDate + safetyReportRetentionPeriod && auditCheck, "Conditions not met for audit");
        auditProvideDate = block.timestamp;
        emit AuditProvided();
    }
}
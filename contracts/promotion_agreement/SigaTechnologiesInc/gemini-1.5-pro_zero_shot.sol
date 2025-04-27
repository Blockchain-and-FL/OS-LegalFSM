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


    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    constructor() {
        partyA.name = "SIGA";
        partyB.name = "MMT";
        effectivePeriod = 5 * 365 days;
        renewalPeriod = 3 * 365 days;
        terminationNoticePeriod = 90 days;
        competingProductsRestriction = true;
        auditRights = true;
        patentOwnership = partyA.name;
        safetyReportRetentionPeriod = 10 * 365 days;
        annualSalesThreshold = 1000000;
        lowerPercentage = 5 * 10**16; // 5% represented as a fixed-point number
        higherPercentage = 10 * 10**16; // 10% represented as a fixed-point number
        currentState = State.Draft;
    }


    modifier onlyParty(string memory _partyName) {
        require(
            keccak256(bytes(msg.sender)) == keccak256(bytes(partyA.name)) ||
            keccak256(bytes(msg.sender)) == keccak256(bytes(partyB.name)),
            "Only parties can call this function."
        );
         _;
    }

    event SignedAgreement(string party);
    event TerminatedWrittenNotice(uint256 terminationNoticeDate);
    event TerminatedAgreement(uint256 terminationDate);
    event RenewedAgreement(uint256 newEndDate);
    event ViolatedAgreement(uint256 violatedDate);
    event CalculatedAnnualPromotionFee(uint256 promotionFee);
    event AuditProvided(uint256 auditProvideDate);


    function signAgreement() public onlyParty(msg.sender) {
        require(currentState == State.Draft, "Agreement is not in draft state.");

        if (msg.sender == partyA.name) {
            partyA.signed = true;
        } else if (msg.sender == partyB.name) {
            partyB.signed = true;
        }

        emit SignedAgreement(msg.sender);

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
        }
    }

    function terminateWrittenNotice() public onlyParty(msg.sender) {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Notice period has passed.");

        terminationNoticeDate = block.timestamp;
        emit TerminatedWrittenNotice(terminationNoticeDate);
    }

    function terminateAgreement() public onlyParty(msg.sender) {
        require(currentState == State.Active, "Agreement is not active.");
        require(terminationNoticeDate != 0, "Termination notice not given");

        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit TerminatedAgreement(terminationDate);
    }

    function renewAgreement() public onlyParty(msg.sender){
         require(currentState == State.Active, "Agreement is not active.");
         require(terminationNoticeDate == 0, "Termination notice is active.");
         require(block.timestamp > endDate, "Agreement is still active.");
         
         endDate = endDate + renewalPeriod;
         isRenewed = true;
         emit RenewedAgreement(endDate);

    }

    function checkCompetingProductsUsage() public onlyParty(partyB.name){
        require(currentState == State.Active, "Agreement is not active.");
        require(competingProductsRestriction == true, "Competing products not restricted.");

        violatedDate = block.timestamp;
        currentState = State.Violated;
        emit ViolatedAgreement(violatedDate);

    }

    function calculateAnnualPromotionFee(uint256 _annualSalesRevenue) public onlyParty(partyB.name){
        require(currentState == State.Active, "Agreement is not active.");
        require(_annualSalesRevenue > annualSalesThreshold, "Sales revenue did not meet threshold.");

        if(_annualSalesRevenue > annualSalesThreshold){
             promotionFee = (_annualSalesRevenue * higherPercentage) / 10**18; // Adjust for fixed-point
        } else {
             promotionFee = (_annualSalesRevenue * lowerPercentage) / 10**18; // Adjust for fixed-point
        }
        emit CalculatedAnnualPromotionFee(promotionFee);
    }

    function auditProvide(bool _auditCheck) public onlyParty(partyB.name) {
         require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp > endDate + safetyReportRetentionPeriod, "Retention period not over.");
        require(_auditCheck == true, "Audit check failed.");

         auditProvideDate = block.timestamp;
         emit AuditProvided(auditProvideDate);
    }
}
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {

    enum State { draft, active, expired, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public effectivePeriod = 3 * 365 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public renewDate;
    uint256 public endDate;
    uint256 public violatedDate;
    uint256 public renewNoticeDate;
    uint256 public renewNoticePeriod = 90 days;
    uint256 public renewPeriod = 3 * 365 days;
    uint256 public terminationNoticePeriod = 90 days;
    uint256 public priceAdjustmentNoticePeriod = 90 days;
    uint256[] public priceEachYear;
    uint256 public nextPriceIncreaseDate;
    uint256 public receiveProductDate;
    bool public isRenewed;
    bool public exclusiveDistribution = true;
    bool public minimumPriceGuarantee = true;
    bool public defectiveReported;
    string public intellectualPropertyRights;

    event StateTransition(State from, State to);
    event sign_agreement();
    event check_agreement_expiration();
    event renew_notice();
    event first_year_price();
    event request_price_adjustment();
    event breach_exclusive_distribution();
    event receive_products();
    event report_defective_products();
    event process_defective_products();
    event dispute_intellectual_property();
    event provide_termination_notice();
    event terminate_agreement();

    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Unauthorized: Only partyA can perform this action.");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized: Only partyB can perform this action.");
        _;
    }

    constructor() {
        partyA.name = "B & C General Warehouse Corporation LLC";
        partyB.name = "Distributor";
        // Assume that the deployer of this contract is partyA; addresses need to be assigned outside this contract
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if(msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if(msg.sender == partyB.wallet) {
            partyB.signed = true;
        } else {
            revert("Unauthorized actor.");
        }
        
        if(partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextPriceIncreaseDate = executionDate + 365 days;
            currentState = State.active;
            emit sign_agreement();
            emit StateTransition(State.draft, State.active);
        }
    }

    function checkAgreementExpiration() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > executionDate + effectivePeriod, "Agreement not yet expired.");
        require(!isRenewed, "Agreement has been renewed.");
        terminationDate = block.timestamp;
        currentState = State.expired;
        emit check_agreement_expiration();
        emit StateTransition(State.active, State.expired);
    }

    function renewNotice() public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate - renewNoticePeriod, "Past renew notice period.");
        renewNoticeDate = block.timestamp;
        endDate += renewPeriod;
        isRenewed = true;
        emit renew_notice();
    }

    function setFirstYearPrice(uint256 firstYearPrice) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > executionDate + 365 days, "After first year only.");
        require(priceEachYear.length == 0, "First year price already set.");
        priceEachYear.push(firstYearPrice);
        emit first_year_price();
    }

    function requestPriceAdjustment(uint256 price) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= nextPriceIncreaseDate - priceAdjustmentNoticePeriod, "Too late for price adjustment.");
        if(priceEachYear.length > 0) {
            uint256 lastYearPrice = priceEachYear[priceEachYear.length - 1];
            require(price <= lastYearPrice + (lastYearPrice * 5 / 100), "Price increase limit exceeded.");
        }
        nextPriceIncreaseDate += 365 days;
        priceEachYear.push(price);
        emit request_price_adjustment();
    }

    function breachExclusiveDistribution(bool exDistribution) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(!exDistribution, "Exclusive distribution not breached.");
        violatedDate = block.timestamp;
        currentState = State.violated;
        emit breach_exclusive_distribution();
        emit StateTransition(State.active, State.violated);
    }

    function receiveProducts() public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        receiveProductDate = block.timestamp;
        emit receive_products();
    }

    function reportDefectiveProducts() public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= receiveProductDate + 7 days, "Defect reporting period expired.");
        defectiveReported = true;
        receiveProductDate = 0; // Reset product receive date
        emit report_defective_products();
    }

    function processDefectiveProducts() public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(defectiveReported, "No defective products reported.");
        defectiveReported = false;
        emit process_defective_products();
    }

    function disputeIntellectualProperty(string memory ipRights) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(keccak256(bytes(ipRights)) != keccak256(bytes(partyA.name)), "IP Rights are not disputed.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit dispute_intellectual_property();
        emit StateTransition(State.active, State.terminated);
    }

    function provideTerminationNotice() public {
        require(currentState == State.active, "Invalid state transition.");
        terminationNoticeDate = block.timestamp;
        emit provide_termination_notice();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination notice period not yet passed.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }
}

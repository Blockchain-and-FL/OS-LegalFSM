// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSM {
    enum State { Draft, Active, Expired, Terminated, Violated }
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
    bool public isRenewed = false;
    uint256 public renewNoticePeriod = 90 days;
    uint256 public renewPeriod = 3 * 365 days;
    uint256 public terminationNoticePeriod = 90 days;
    bool public exclusiveDistribution = true;
    uint256 public priceAdjustmentNoticePeriod = 90 days;
    uint256[] public priceEachYear;
    uint256 public priceIncreaseLimit = 5;
    bool public minimumPriceGuarantee = true;
    string public intellectualPropertyRights;
    uint256 public productDefectNoticePeriod = 7 days;
    uint256 public receiveProductDate;
    bool public defectiveReported = false;
    uint256 public nextPriceIncreaseDate;

    event StateTransition(State from, State to);
    event SignAgreement();
    event CheckAgreementExpiration();
    event RenewNotice();
    event FirstYearPrice(uint256 price);
    event RequestPriceAdjustment(uint256 price);
    event BreachExclusiveDistribution();
    event ReceiveProducts();
    event ReportDefectiveProducts();
    event ProcessDefectiveProducts();
    event DisputeIntellectualProperty();
    event ProvideTerminationNotice();
    event TerminateAgreement();

    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Unauthorized: Only party A can perform this action.");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized: Only party B can perform this action.");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized: Only either party can perform this action.");
        _;
    }

    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party("B & C General Warehouse Corporation LLC", _partyAWallet, false);
        partyB = Party("Distributor", _partyBWallet, false);
        currentState = State.Draft;
        intellectualPropertyRights = partyA.name;
    }

    function signAgreement() public onlyEitherParty {
        require(currentState == State.Draft, "Invalid state transition.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        }else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextPriceIncreaseDate = executionDate + 365 days;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

        emit SignAgreement();
    }

    function checkAgreementExpiration() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > executionDate + effectivePeriod && !isRenewed, "Agreement not expired.");

        terminationDate = block.timestamp;
        currentState = State.Expired;
        emit CheckAgreementExpiration();
        emit StateTransition(State.Active, State.Expired);
    }

    function renewNotice() public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < endDate - renewNoticePeriod, "Too late for renew notice.");

        renewNoticeDate = block.timestamp;
        endDate += renewPeriod;
        isRenewed = true;
        emit RenewNotice();
    }

    function firstYearPrice(uint256 firstYearPrice) public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > executionDate + 365 days && priceEachYear.length == 0, "Conditions not met for first year price.");

        priceEachYear.push(firstYearPrice);
        emit FirstYearPrice(firstYearPrice);
    }

    function requestPriceAdjustment(uint256 price) public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp >= nextPriceIncreaseDate - priceAdjustmentNoticePeriod, "Outside price adjustment notice period.");

        if (priceEachYear.length > 0) {
            uint256 lastYearPrice = priceEachYear[priceEachYear.length - 1];
            require(price <= lastYearPrice + (lastYearPrice * priceIncreaseLimit / 100), "Price increase limit exceeded.");
        }

        nextPriceIncreaseDate += 365 days;
        priceEachYear.push(price);
        emit RequestPriceAdjustment(price);
    }

    function breachExclusiveDistribution() public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        require(!exclusiveDistribution, "Exclusive distribution condition is not breached.");

        violatedDate = block.timestamp;
        currentState = State.Violated;
        emit BreachExclusiveDistribution();
        emit StateTransition(State.Active, State.Violated);
    }

    function receiveProducts() public onlyPartyB {
        require(currentState == State.Active, "Invalid state.");

        receiveProductDate = block.timestamp;
        emit ReceiveProducts();
    }

    function reportDefectiveProducts() public onlyPartyB {
        require(currentState == State.Active, "Invalid state.");
        require(block.timestamp <= receiveProductDate + productDefectNoticePeriod, "Defect notice period expired.");

        defectiveReported = true;
        receiveProductDate = 0;
        emit ReportDefectiveProducts();
    }

    function processDefectiveProducts() public onlyPartyA {
        require(currentState == State.Active, "Invalid state.");
        require(defectiveReported, "No defects reported to process.");

        defectiveReported = false;
        emit ProcessDefectiveProducts();
    }

    function disputeIntellectualProperty() public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(keccak256(abi.encodePacked(intellectualPropertyRights)) != keccak256(abi.encodePacked(partyA.name)), "No intellectual property dispute.");

        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit DisputeIntellectualProperty();
        emit StateTransition(State.Active, State.Terminated);
    }

    function provideTerminationNotice() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state.");

        terminationNoticeDate = block.timestamp;
        emit ProvideTerminationNotice();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination notice period not met.");

        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }
}
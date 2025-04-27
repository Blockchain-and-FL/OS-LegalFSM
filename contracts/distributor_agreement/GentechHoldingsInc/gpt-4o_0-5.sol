// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {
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
    bool public isRenewed;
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
    uint256 public nextPriceIncreaseDate;
    uint256 public receiveProductDate;
    bool public defectiveReported;

    event SignAgreement();
    event CheckAgreementExpiration();
    event RenewNotice();
    event FirstYearPrice(uint256 firstYearPrice);
    event RequestPriceAdjustment(uint256 price);
    event BreachExclusiveDistribution();
    event ReceiveProducts();
    event ReportDefectiveProducts();
    event ProcessDefectiveProducts();
    event DisputeIntellectualProperty();
    event ProvideTerminationNotice();
    event TerminateAgreement();
    event StateTransition(State from, State to);

    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party("B & C General Warehouse Corporation LLC", _partyAWallet, false);
        partyB = Party("Distributor", _partyBWallet, false);
        currentState = State.Draft;
    }

    modifier onlyInState(State state) {
        require(currentState == state, "Invalid state.");
        _;
    }

    modifier onlyActor(address actor) {
        require(msg.sender == actor, "Unauthorized actor.");
        _;
    }

    function signAgreement() public onlyInState(State.Draft) {
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextPriceIncreaseDate = executionDate + 365 days;
            currentState = State.Active;
            emit SignAgreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function checkAgreementExpiration() public onlyInState(State.Active) {
        require(block.timestamp > executionDate + effectivePeriod && !isRenewed, "Agreement not expired.");
        terminationDate = block.timestamp;
        currentState = State.Expired;
        emit CheckAgreementExpiration();
        emit StateTransition(State.Active, State.Expired);
    }

    function renewNotice() public onlyInState(State.Active) onlyActor(partyB.wallet) {
        require(block.timestamp < endDate - renewNoticePeriod, "Renew notice period passed.");
        renewNoticeDate = block.timestamp;
        endDate += renewPeriod;
        isRenewed = true;
        emit RenewNotice();
    }

    function firstYearPrice(uint256 firstYearPrice) public onlyInState(State.Active) onlyActor(partyA.wallet) {
        require(block.timestamp > executionDate + 365 days && priceEachYear.length == 0, "First year pricing conditions not met.");
        priceEachYear.push(firstYearPrice);
        emit FirstYearPrice(firstYearPrice);
    }

    function requestPriceAdjustment(uint256 price) public onlyInState(State.Active) onlyActor(partyA.wallet) {
        require(block.timestamp <= nextPriceIncreaseDate - priceAdjustmentNoticePeriod, "Price adjustment notice period passed.");
        if (priceEachYear.length > 0) {
            uint256 lastYearPrice = priceEachYear[priceEachYear.length - 1];
            require(price <= lastYearPrice + (lastYearPrice * priceIncreaseLimit / 100), "Price increase limit exceeded.");
        }
        nextPriceIncreaseDate += 365 days;
        priceEachYear.push(price);
        emit RequestPriceAdjustment(price);
    }

    function breachExclusiveDistribution(bool _exclusiveDistribution) public onlyInState(State.Active) onlyActor(partyA.wallet) {
        require(!_exclusiveDistribution, "Exclusive distribution not breached.");
        violatedDate = block.timestamp;
        currentState = State.Violated;
        emit BreachExclusiveDistribution();
        emit StateTransition(State.Active, State.Violated);
    }

    function receiveProducts() public onlyInState(State.Active) onlyActor(partyB.wallet) {
        receiveProductDate = block.timestamp;
        emit ReceiveProducts();
    }

    function reportDefectiveProducts() public onlyInState(State.Active) onlyActor(partyB.wallet) {
        require(block.timestamp <= receiveProductDate + productDefectNoticePeriod, "Product defect notice period passed.");
        defectiveReported = true;
        receiveProductDate = 0;
        emit ReportDefectiveProducts();
    }

    function processDefectiveProducts() public onlyInState(State.Active) onlyActor(partyA.wallet) {
        require(defectiveReported, "No defective products reported.");
        defectiveReported = false;
        emit ProcessDefectiveProducts();
    }

    function disputeIntellectualProperty(string memory _intellectualPropertyRights) public onlyInState(State.Active) onlyActor(partyB.wallet) {
        require(keccak256(bytes(_intellectualPropertyRights)) != keccak256(bytes(partyA.name)), "Intellectual property rights not disputed.");
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit DisputeIntellectualProperty();
        emit StateTransition(State.Active, State.Terminated);
    }

    function provideTerminationNotice() public onlyInState(State.Active) {
        terminationNoticeDate = block.timestamp;
        emit ProvideTerminationNotice();
    }

    function terminateAgreement() public onlyInState(State.Active) {
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination notice period not passed.");
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }
}
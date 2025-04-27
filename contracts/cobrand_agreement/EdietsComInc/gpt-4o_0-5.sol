// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public effectivePeriod = 2 * 365 days;
    bool public isRenewed = false;
    uint256 public renewPeriod = 12 * 30 days;
    uint256 public terminationNoticePeriod = 60 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public nextPriceIncreaseDate;
    uint256 public adCompensateNoticeDate;
    uint256 public adCompensateFinishDate;
    bool public adImpressionStatus = true;
    string public violationDetails;
    uint256 public violationDate;
    bool public isTerminated = false;
    uint256 public adCompensatePeriod;
    uint256[] public prices = [10000];
    uint256 public priceIncreaseLimit = 20;
    string public IPRights;
    bool public transferStatus = false;
    bool public infringementStatus = false;

    event StateTransition(State from, State to);
    event SignAgreement();
    event ContractRenewalCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event BreachAdvertisement();
    event TransferContract();
    event AdjustPayment();
    event GuaranteeImpressions();
    event CompensatePeriod();
    event CompensateImpressions();
    event UseIntellectualProperty();
    event BrandInfringement();

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor(address _partyA, address _partyB) {
        partyA = Party("Women.com", _partyA, false);
        partyB = Party("eDiets", _partyB, false);
        IPRights = partyA.name;
        currentState = State.Draft;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        }
        if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            uint256 endDate = executionDate + effectivePeriod;
            nextPriceIncreaseDate = executionDate + 60 days;
            currentState = State.Active;
            emit SignAgreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > executionDate + effectivePeriod, "Contract is still effective.");
        require(!isTerminated, "Contract is terminated.");
        isRenewed = true;
        executionDate += renewPeriod;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= executionDate + effectivePeriod - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= executionDate + effectivePeriod, "Contract has ended.");
        require(terminationNoticeDate != 0, "Termination notice not given.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function breachAdvertisement(bool competitorAdvertisement) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(competitorAdvertisement, "No competitor advertisement.");
        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        currentState = State.Violated;
        emit BreachAdvertisement();
        emit StateTransition(State.Active, State.Violated);
    }

    function transferContract(bool controlChange, bool isCompetitor, address transferParty) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(controlChange, "Control change not approved.");
        require(!isCompetitor, "Transfer to competitor not allowed.");
        transferStatus = true;
        if (msg.sender == partyA.wallet) {
            partyA.wallet = transferParty;
        } else {
            partyB.wallet = transferParty;
        }
        emit TransferContract();
    }

    function adjustPayment(uint256 price) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp > nextPriceIncreaseDate, "Price increase not allowed yet.");
        uint256 lastPrice = prices[prices.length - 1];
        require(price <= lastPrice + (lastPrice * priceIncreaseLimit / 100), "Price increase limit exceeded.");
        prices.push(price);
        nextPriceIncreaseDate += 365 days;
        emit AdjustPayment();
    }

    function guaranteeImpressions(uint256 adImpressions) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(adImpressions < 13000000, "Ad impressions limit exceeded.");
        adImpressionStatus = false;
        emit GuaranteeImpressions();
    }

    function compensatePeriod(uint256 _adCompensatePeriod) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(!adImpressionStatus, "Ad impression status is true.");
        adCompensateNoticeDate = block.timestamp;
        adCompensatePeriod = _adCompensatePeriod;
        emit CompensatePeriod();
    }

    function compensateImpressions() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp <= adCompensateNoticeDate + adCompensatePeriod, "Compensation period expired.");
        adImpressionStatus = true;
        adCompensateFinishDate = block.timestamp;
        emit CompensateImpressions();
    }

    function useIntellectualProperty(bool IPUsageCheck) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(!IPUsageCheck, "IP usage is within contract scope.");
        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        currentState = State.Violated;
        emit UseIntellectualProperty();
        emit StateTransition(State.Active, State.Violated);
    }

    function brandInfringement(bool brandInfringement) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require((block.timestamp > executionDate + effectivePeriod || block.timestamp > terminationDate) && brandInfringement, "Brand infringement conditions not met.");
        infringementStatus = true;
        currentState = State.Violated;
        emit BrandInfringement();
        emit StateTransition(State.Active, State.Violated);
    }
}
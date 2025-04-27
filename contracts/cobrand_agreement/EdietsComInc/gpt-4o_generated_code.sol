// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    // State definition
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    // Party definition
    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    // Contract variables
    uint256 public executionDate;
    uint256 public effectivePeriod = 2 * 365 days;
    bool public isRenewed = false;
    uint256 public renewPeriod = 12 * 30 days;
    uint256 public endDate;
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
    uint256[] public prices;
    uint256 public priceIncreaseLimit = 20;
    string public IPRights;
    bool public transferStatus = false;
    bool public infringementStatus = false;

    // Events
    event SignAgreement(address actor);
    event StateTransition(State from, State to);
    event ContractRenewalCheck();
    event NotifyTermination(address actor);
    event TerminateAgreement();
    event BreachAdvertisement(address actor);
    event TransferContract(address actor, address transferParty);
    event AdjustPayment(uint256 price);
    event GuaranteeImpressions(uint256 adImpressions);
    event CompensatePeriod(uint256 adCompensatePeriod);
    event CompensateImpressions();
    event UseIntellectualProperty(address actor);
    event BrandInfringement(address actor);

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party("Women.com", _partyAWallet, false);
        partyB = Party("eDiets", _partyBWallet, false);
        currentState = State.Draft;
        prices.push(10000);
        IPRights = partyA.name;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");
        
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextPriceIncreaseDate = executionDate + 60 days;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        
        emit SignAgreement(msg.sender);
    }

    function contractRenewalCheck() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > endDate, "Invalid time for renewal.");
        require(!isTerminated, "Contract already terminated.");

        isRenewed = true;
        endDate += renewPeriod;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice period passed.");
        
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination(msg.sender);
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < endDate, "Contract already ended.");
        require(terminationNoticeDate != 0, "No termination notice given.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function breachAdvertisement(bool competitorAdvertisement) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(competitorAdvertisement, "No competitor advertisement breach.");

        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        currentState = State.Violated;
        emit BreachAdvertisement(msg.sender);
        emit StateTransition(State.Active, State.Violated);
    }

    function transferContract(bool controlChange, bool isCompetitor, address transferParty) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(controlChange && !isCompetitor, "Invalid contract transfer conditions.");

        transferStatus = true;
        emit TransferContract(msg.sender, transferParty);
    }

    function adjustPayment(uint256 price) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp > nextPriceIncreaseDate, "Price adjustment not allowed yet.");
        require(price <= prices[prices.length - 1] * (100 + priceIncreaseLimit) / 100, "Price increase limit exceeded.");

        prices.push(price);
        nextPriceIncreaseDate += 365 days;
        emit AdjustPayment(price);
    }

    function guaranteeImpressions(uint256 adImpressions) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(adImpressions < 13000000, "Ad impressions are sufficient.");

        adImpressionStatus = false;
        emit GuaranteeImpressions(adImpressions);
    }

    function compensatePeriod(uint256 _adCompensatePeriod) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(!adImpressionStatus, "Ad impression status is true.");

        adCompensateNoticeDate = block.timestamp;
        adCompensatePeriod = _adCompensatePeriod;
        emit CompensatePeriod(_adCompensatePeriod);
    }

    function compensateImpressions() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp <= adCompensateNoticeDate + adCompensatePeriod, "Compensation period has ended.");

        adImpressionStatus = true;
        adCompensateFinishDate = block.timestamp;
        emit CompensateImpressions();
    }

    function useIntellectualProperty(bool IPUsageCheck) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(!IPUsageCheck, "IP usage check not violated.");

        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        currentState = State.Violated;
        emit UseIntellectualProperty(msg.sender);
        emit StateTransition(State.Active, State.Violated);
    }

    function brandInfringement(bool brandInfringementCheck) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require((block.timestamp > endDate || block.timestamp > terminationDate) && brandInfringementCheck, "Invalid brand infringement conditions.");

        infringementStatus = true;
        currentState = State.Violated;
        emit BrandInfringement(msg.sender);
        emit StateTransition(State.Active, State.Violated);
    }
}
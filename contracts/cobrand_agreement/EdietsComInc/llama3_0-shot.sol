pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address public partyA;
    address public partyB;
    bool public partyASigned;
    bool public partyBSigned;
    uint public executionDate;
    uint public endDate;
    bool public isRenewed;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public nextPriceIncreaseDate;
    uint public adCompensateNoticeDate;
    uint public adCompensateFinishDate;
    bool public adImpressionStatus;
    string public violationDetails;
    uint public violationDate;
    bool public isTerminated;
    uint public adCompensatePeriod;
    uint[] public prices;
    uint public priceIncreaseLimit;
    address public IPRights;
    bool public transferStatus;
    bool public infringementStatus;

    // Enum for states
    enum State { initialization, active, terminated, violated }

    // Current state
    State public currentState;

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only party A can call this function");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only party B can call this function");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only either party can call this function");
        _;
    }

    // Constructor
    constructor() {
        partyA = address("Women.com");
        partyB = address("eDiets");
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        endDate = 0;
        isRenewed = false;
        renewPeriod = 12 * 30 days;
        terminationNoticePeriod = 60 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        nextPriceIncreaseDate = 0;
        adCompensateNoticeDate = 0;
        adCompensateFinishDate = 0;
        adImpressionStatus = true;
        violationDetails = "";
        violationDate = 0;
        isTerminated = false;
        adCompensatePeriod = 0;
        prices = [10000];
        priceIncreaseLimit = 20;
        IPRights = partyA;
        transferStatus = false;
        infringementStatus = false;
        currentState = State.initialization;
    }

    // Transition functions
    function signAgreement() public onlyEitherParty {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            endDate = executionDate + 2 * 365 days;
            nextPriceIncreaseDate = executionDate + 60 days;
            currentState = State.active;
        }
    }

    function contractRenewalCheck() public {
        require(block.timestamp > endDate && !isTerminated, "Contract renewal check failed");
        isRenewed = true;
        endDate += renewPeriod;
    }

    function notifyTermination() public onlyEitherParty {
        require(block.timestamp < endDate - terminationNoticePeriod, "Termination notice period not met");
        terminationNoticeDate = block.timestamp;
    }

    function terminateAgreement() public onlyEitherParty {
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Termination conditions not met");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
    }

    function breachAdvertisement(bool competitorAdvertisement) public onlyEitherParty {
        require(competitorAdvertisement, "Breach of advertisement detected");
        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        currentState = State.violated;
    }

    function transferContract(bool controlChange, bool isCompetitor, address transferParty) public onlyEitherParty {
        require(controlChange && !isCompetitor, "Transfer contract conditions not met");
        transferStatus = true;
        partyA = transferParty;
    }

    function adjustPayment(uint price) public onlyPartyA {
        require(block.timestamp > nextPriceIncreaseDate, "Price increase date not met");
        require((price - prices[prices.length - 1]) / prices[prices.length - 1] * 100 <= priceIncreaseLimit, "Price increase limit exceeded");
        prices.push(price);
        nextPriceIncreaseDate += 365 days;
    }

    function guaranteeImpressions(uint adImpressions) public onlyPartyA {
        require(adImpressions < 13000000, "Guaranteed impressions not met");
        adImpressionStatus = false;
    }

    function compensatePeriod(uint adCompensatePeriod) public onlyPartyB {
        require(!adImpressionStatus, "Ad impression status not met");
        adCompensateNoticeDate = block.timestamp;
        adCompensatePeriod = adCompensatePeriod;
    }

    function compensateImpressions() public onlyPartyA {
        require(block.timestamp > adCompensateNoticeDate + adCompensatePeriod, "Compensate impressions period not met");
        adImpressionStatus = true;
        adCompensateFinishDate = block.timestamp;
    }

    function useIntellectualProperty(bool IPUsageCheck) public onlyEitherParty {
        require(!IPUsageCheck, "IP usage out of contract scope");
        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        currentState = State.violated;
    }

    function brandInfringement(bool brandInfringement) public onlyEitherParty {
        require((block.timestamp > endDate || block.timestamp > terminationDate) && brandInfringement, "Brand infringement detected");
        infringementStatus = true;
        currentState = State.violated;
    }
}

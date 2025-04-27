// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {
    
    struct Party {
        string name;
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
    uint256[] public prices;
    uint256 public priceIncreaseLimit = 20;
    string public IPRights;
    bool public transferStatus = false;
    bool public infringementStatus = false;
    uint256 public endDate;
    
    event AgreementSigned(address indexed actor);
    event AgreementRenewed();
    event TerminationNotified(address indexed actor);
    event AgreementTerminated();
    event AdvertisementBreach(string details);
    event ContractTransferred(address indexed transferParty);
    event PaymentAdjusted(uint256 newPrice);
    event ImpressionGuaranteeFailed();
    event CompensatePeriodNotified(uint256 adCompensatePeriod);
    event ImpressionsCompensated();
    event IntellectualPropertyBreach(string details);
    event BrandInfringementRecorded();

    enum State { Draft, Active, Terminated, Violated }
    State public state = State.Draft;

    modifier inState(State _state) {
        require(state == _state, "Invalid state.");
        _;
    }

    constructor() {
        partyA = Party("Women.com", false);
        partyB = Party("eDiets", false);
        prices.push(10000);
        IPRights = partyA.name;
    }
    
    function signAgreement() public inState(State.Draft) {
        if (keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyA.name))) {
            partyA.signed = true;
        } else if (keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyB.name))) {
            partyB.signed = true;
        }
        
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextPriceIncreaseDate = executionDate + 60 days;
            state = State.Active;
            emit AgreementSigned(msg.sender);
        }
    }

    function contractRenewalCheck() public inState(State.Active) {
        require(block.timestamp > endDate && !isTerminated, "Contract renewal not possible.");
        isRenewed = true;
        endDate += renewPeriod;
        emit AgreementRenewed();
    }

    function notifyTermination() public inState(State.Active) {
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late for termination notice.");
        terminationNoticeDate = block.timestamp;
        emit TerminationNotified(msg.sender);
    }

    function terminateAgreement() public inState(State.Active) {
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Cannot terminate.");
        terminationDate = block.timestamp;
        isTerminated = true;
        state = State.Terminated;
        emit AgreementTerminated();
    }

    function breachAdvertisement(bool competitorAdvertisement) public inState(State.Active) {
        require(competitorAdvertisement, "Condition not met.");
        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        state = State.Violated;
        emit AdvertisementBreach(violationDetails);
    }

    function transferContract(bool controlChange, bool isCompetitor, address transferParty) public inState(State.Active) {
        require(controlChange && !isCompetitor, "Transfer conditions not met.");
        transferStatus = true;
        emit ContractTransferred(transferParty);
    }

    function adjustPayment(uint256 price) public inState(State.Active) {
        require(msg.sender == partyA.name, "Only party A can adjust payment.");
        require(block.timestamp > nextPriceIncreaseDate, "Not eligible for price adjustment.");
        uint256 lastPrice = prices[prices.length - 1];
        require((price - lastPrice) * 100 / lastPrice <= priceIncreaseLimit, "Price increase exceeds limit.");
        
        prices.push(price);
        nextPriceIncreaseDate += 365 days;
        emit PaymentAdjusted(price);
    }

    function guaranteeImpressions(uint256 adImpressions) public inState(State.Active) {
        require(msg.sender == partyA.name, "Only party A can guarantee impressions.");
        require(adImpressions < 13000000, "Conditions not met for impressions.");
        adImpressionStatus = false;
        emit ImpressionGuaranteeFailed();
    }

    function compensatePeriod(uint256 _adCompensatePeriod) public inState(State.Active) {
        require(msg.sender == partyB.name, "Only party B can set compensate period.");
        require(!adImpressionStatus, "Compensate conditions not met.");
        
        adCompensateNoticeDate = block.timestamp;
        adCompensatePeriod = _adCompensatePeriod;
        emit CompensatePeriodNotified(adCompensatePeriod);
    }

    function compensateImpressions() public inState(State.Active) {
        require(msg.sender == partyA.name, "Only party A can compensate impressions.");
        require(block.timestamp <= adCompensateNoticeDate + adCompensatePeriod, "Compensation period expired.");
        
        adImpressionStatus = true;
        adCompensateFinishDate = block.timestamp;
        emit ImpressionsCompensated();
    }

    function useIntellectualProperty(bool IPUsageCheck) public inState(State.Active) {
        require(!IPUsageCheck, "IP Usage is valid.");
        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        state = State.Violated;
        emit IntellectualPropertyBreach(violationDetails);
    }

    function brandInfringement(bool brandInfringement) public inState(State.Active) {
        require((block.timestamp > endDate || (terminationDate != 0 && block.timestamp > terminationDate)) 
                && brandInfringement, "Infringement conditions not met.");
        
        infringementStatus = true;
        state = State.Violated;
        emit BrandInfringementRecorded();
    }
}
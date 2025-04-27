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
    uint256 public effectivePeriod = 2 * 365 days;
    bool public isRenewed;
    uint256 public renewPeriod = 12 * 30 days;
    uint256 public terminationNoticePeriod = 60 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public nextPriceIncreaseDate;
    uint256 public adCompensateNoticeDate;
    uint256 public adCompensateFinishDate;
    bool public adImpressionStatus;
    string public violationDetails;
    uint256 public violationDate;
    bool public isTerminated;
    uint256 public adCompensatePeriod;
    uint256[] public prices;
    uint256 public priceIncreaseLimit = 20 * 100; // percentage represented as parts per thousand. 20% is 200.
    string public IPRights;
    bool public transferStatus;
    bool public infringementStatus;

    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    constructor() {
        partyA.name = "Women.com";
        partyB.name = "eDiets";
        adImpressionStatus = true;
        IPRights = partyA.name;
        currentState = State.Draft;
        prices.push(10000);
    }

    event StateChanged(State newState);
    event AgreementSigned(address signer);
    event ContractRenewalCheck();
    event TerminationNotified(address notifier);
    event AgreementTerminated(address terminator);
    event AdvertisementBreached(address reporter);
    event ContractTransferred(address newActor);
    event PaymentAdjusted(uint256 newPrice);
    event ImpressionsGuaranteed();
    event CompensatePeriodSet(uint256 period);
    event ImpressionsCompensated();
    event IntellectualPropertyUsed(address reporter);
    event BrandInfringementReported(address reporter);

    modifier onlyParty(string memory _partyName) {
        require(msg.sender == address(this) || (keccak256(abi.encodePacked(partyA.name)) == keccak256(abi.encodePacked(_partyName)) && partyA.signed) || (keccak256(abi.encodePacked(partyB.name)) == keccak256(abi.encodePacked(_partyName)) && partyB.signed),"Unauthorized");
        _;
    }

    function signAgreement() external {
        require(currentState == State.Draft, "Agreement not in draft state");
         if (keccak256(abi.encodePacked(partyA.name)) == keccak256(abi.encodePacked(msg.sender))) {
             partyA.signed = true;
         } else if (keccak256(abi.encodePacked(partyB.name)) == keccak256(abi.encodePacked(msg.sender))) {
             partyB.signed = true;
         } else {
             revert();
         }
        emit AgreementSigned(msg.sender);

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextPriceIncreaseDate = executionDate + 60 days;
            currentState = State.Active;
            emit StateChanged(State.Active);
        }
    }


    function contractRenewalCheck() external {
        require(currentState == State.Active, "Agreement not in active state");
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met");

        isRenewed = true;
        endDate = endDate + renewPeriod;
        emit ContractRenewalCheck();
    }


    function notifyTermination() external {
        require(currentState == State.Active, "Agreement not in active state");
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late to notify termination");

         if (!(keccak256(abi.encodePacked(partyA.name)) == keccak256(abi.encodePacked(msg.sender))) && !(keccak256(abi.encodePacked(partyB.name)) == keccak256(abi.encodePacked(msg.sender)))) {
             revert();
         }

        terminationNoticeDate = block.timestamp;
        emit TerminationNotified(msg.sender);
    }


    function terminateAgreement() external {
        require(currentState == State.Active, "Agreement not in active state");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Termination conditions not met");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateChanged(State.Terminated);
        emit AgreementTerminated(msg.sender);
    }


    function breachAdvertisement(bool competitorAdvertisement) external {
        require(currentState == State.Active, "Agreement not in active state");
        require(competitorAdvertisement, "No breach detected");

        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        currentState = State.Violated;
        emit StateChanged(State.Violated);
        emit AdvertisementBreached(msg.sender);
    }

    function transferContract(bool controlChange, bool isCompetitor, string memory transferParty) external {
        require(currentState == State.Active, "Agreement not in active state");
        require(controlChange && !isCompetitor, "Transfer conditions not met");
        transferStatus = true;

        if (keccak256(abi.encodePacked(partyA.name)) == keccak256(abi.encodePacked(msg.sender))) {
            partyA.name = transferParty;
        } else if (keccak256(abi.encodePacked(partyB.name)) == keccak256(abi.encodePacked(msg.sender))) {
            partyB.name = transferParty;
        }
        emit ContractTransferred(msg.sender); // Using msg.sender as proxy for transferParty
    }

    function adjustPayment(uint256 price) external onlyParty(partyA.name) {
        require(currentState == State.Active, "Agreement not in active state");
        require(block.timestamp > nextPriceIncreaseDate, "Too early for price adjustment");
        // Assuming last year's price is the last entry in prices array. Simplification for demonstration purposes.
        require(((price * 1000) / prices[prices.length-1]) <= (1000 + priceIncreaseLimit), "Price increase exceeds limit"); 

        prices.push(price);
        nextPriceIncreaseDate = nextPriceIncreaseDate + 365 days;
        emit PaymentAdjusted(price);
    }


    function guaranteeImpressions(uint256 adImpressions) external onlyParty(partyA.name) {
         require(currentState == State.Active, "Agreement not in active state");
        require(adImpressions < 13000000, "Impressions guarantee met"); 

        adImpressionStatus = false;
        emit ImpressionsGuaranteed();
    }


    function compensatePeriod(uint256 _adCompensatePeriod) external onlyParty(partyB.name) {
        require(currentState == State.Active, "Agreement not in active state");
        require(!adImpressionStatus, "Impressions are sufficient, no need for compensation");

        adCompensateNoticeDate = block.timestamp;
        adCompensatePeriod = _adCompensatePeriod;
        emit CompensatePeriodSet(_adCompensatePeriod);
    }



    function compensateImpressions() external onlyParty(partyA.name) {
        require(currentState == State.Active, "Agreement not in active state");
        require(block.timestamp < adCompensateNoticeDate + adCompensatePeriod , "Compensation period expired");

        adImpressionStatus = true;
        adCompensateFinishDate = block.timestamp;
        emit ImpressionsCompensated();

    }

    function useIntellectualProperty(bool IPUsageCheck) external {
        require(currentState == State.Active, "Agreement not in active state");
        require(!IPUsageCheck, "No IP violation detected");


        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        currentState = State.Violated;
        emit StateChanged(State.Violated);
        emit IntellectualPropertyUsed(msg.sender);

    }


    function brandInfringement(bool _brandInfringement) external {
         require(currentState == State.Active, "Agreement not in active state");
        require((block.timestamp > endDate || block.timestamp > terminationDate) && _brandInfringement, "Brand infringement conditions not met");


        infringementStatus = true;
        currentState = State.Violated;
        emit StateChanged(State.Violated);
        emit BrandInfringementReported(msg.sender);

    }
}
pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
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
    uint256 public priceIncreaseLimit = 20 * 100; //20% represented as basis points
    string public IPRights;
    bool public transferStatus;
    bool public infringementStatus;


    constructor(address _partyAAddress, address _partyBAddress) {
        partyA.name = "Women.com";
        partyB.name = "eDiets";
        partyA.wallet = _partyAAddress;
        partyB.wallet = _partyBAddress;
        currentState = State.draft;
        prices.push(10000);
        IPRights = partyA.name;
    }

    event StateTransition(State from, State to);
    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event breach_advertisement();
    event transfer_contract();
    event adjust_payment();
    event guarantee_impressions();
    event compensate_period();
    event compensate_impressions();
    event use_intellectual_property();
    event brand_infringement();
    event make_payment();


    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextPriceIncreaseDate = executionDate + 60 days;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met.");

        isRenewed = true;
        endDate = endDate + renewPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late for termination notice.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }


    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Termination conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function breachAdvertisement(bool competitorAdvertisement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(competitorAdvertisement, "No breach detected.");

        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        currentState = State.violated;
        emit breach_advertisement();
        emit StateTransition(State.active, State.violated);
    }

    function transferContract(bool controlChange, bool isCompetitor, address transferParty) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(controlChange && !isCompetitor, "Transfer conditions not met.");

        transferStatus = true;
        if (msg.sender == partyA.wallet) {
            partyA.wallet = transferParty;
        } else {
            partyB.wallet = transferParty;
        }
        emit transfer_contract();
    }

    function adjustPayment(uint256 price) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp > nextPriceIncreaseDate, "Too early for price adjustment.");
        // Assuming last year's price is the last element in prices array
        require(((price * 10000) / prices[prices.length - 1]) - 10000 <= priceIncreaseLimit, "Price increase exceeds limit.");


        prices.push(price);
        nextPriceIncreaseDate = nextPriceIncreaseDate + 365 days;
        emit adjust_payment();
    }


    function guaranteeImpressions(uint256 adImpressions) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(adImpressions < 13000000, "Impressions guarantee met.");

        adImpressionStatus = false;
        emit guarantee_impressions();
    }

    function compensatePeriod(uint256 _adCompensatePeriod) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(!adImpressionStatus, "Impressions are sufficient, no compensation needed.");

        adCompensateNoticeDate = block.timestamp;
        adCompensatePeriod = _adCompensatePeriod;
        emit compensate_period();
    }

    function compensateImpressions() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp <= adCompensateNoticeDate + adCompensatePeriod, "Compensation period expired.");

        adImpressionStatus = true;
        adCompensateFinishDate = block.timestamp;
        emit compensate_impressions();
    }


    function useIntellectualProperty(bool IPUsageCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(!IPUsageCheck, "No IP violation detected.");

        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        currentState = State.violated;
        emit use_intellectual_property();
        emit StateTransition(State.active, State.violated);
    }


    function brandInfringement(bool _brandInfringement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require((block.timestamp > endDate || (terminationDate != 0 && block.timestamp > terminationDate)) && _brandInfringement, "Brand infringement conditions not met.");

        infringementStatus = true;
        currentState = State.violated;
        emit brand_infringement();
        emit StateTransition(State.active, State.violated);
    }



     function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }


}
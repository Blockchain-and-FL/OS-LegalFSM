pragma solidity ^0.8.0;

contract Agreement {
    // State definitions
    enum State { draft, active, terminated, violated }
    State public currentState;

    // Party definitions
    address public partyAwallet;
    address public partyBwallet;
    string public partyAname = "Women.com";
    string public partyBname = "eDiets";

    // Contract variables
    bool public partyAsigned;
    bool public partyBsigned;
    uint public executionDate;
    uint public endDate;
    bool public isRenewed;
    uint public renewPeriod = 12 * 30 days;
    uint public terminationNoticePeriod = 60 days;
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
    uint[] public prices = [10000];
    uint public priceIncreaseLimit = 20;
    string public IPRights = partyAname;
    bool public transferStatus;
    bool public infringementStatus;

    // Events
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
    event StateTransition(State from, State to);

    // Modifiers
    modifier onlyActor(string memory actorName) {
        require(msg.sender == partyAwallet || msg.sender == partyBwallet);
        _;
    }

    // Functions
    constructor() {
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyAwallet || msg.sender == partyBwallet, "Unauthorized party.");

        if (msg.sender == partyAwallet) {
            partyAsigned = true;
        } else {
            partyBsigned = true;
        }

        if (partyAsigned && partyBsigned) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextPriceIncreaseDate = executionDate + 60 days;
        }

        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= endDate && !isTerminated, "Invalid contract renewal check.");

        isRenewed = true;
        endDate += renewPeriod;

        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyAwallet || msg.sender == partyBwallet, "Unauthorized party.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice period has passed.");

        terminationNoticeDate = block.timestamp;

        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Invalid termination.");

        terminationDate = block.timestamp;
        isTerminated = true;

        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function breachAdvertisement(bool competitorAdvertisement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyAwallet || msg.sender == partyBwallet, "Unauthorized party.");
        require(competitorAdvertisement, "Invalid breach advertisement.");

        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";

        currentState = State.violated;
        emit breach_advertisement();
        emit StateTransition(State.active, State.violated);
    }

    function transferContract(bool controlChange, bool isCompetitor, address transferParty) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyAwallet || msg.sender == partyBwallet, "Unauthorized party.");
        require(controlChange && !isCompetitor, "Invalid transfer contract.");

        transferStatus = true;
        // Update actor
        if (msg.sender == partyAwallet) {
            partyAwallet = transferParty;
        } else {
            partyBwallet = transferParty;
        }

        emit transfer_contract();
    }

    function adjustPayment(uint price) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyAwallet, "Unauthorized party.");
        require(block.timestamp >= nextPriceIncreaseDate, "Invalid payment adjustment.");
        require((price - prices[prices.length - 1]) / prices[prices.length - 1] * 100 <= priceIncreaseLimit, "Invalid price increase rate.");

        prices.push(price);
        nextPriceIncreaseDate = nextPriceIncreaseDate + 365 days;

        emit adjust_payment();
    }

    function guaranteeImpressions(uint adImpressions) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyAwallet, "Unauthorized party.");
        require(adImpressions < 13000000, "Invalid guarantee impressions.");

        adImpressionStatus = false;

        emit guarantee_impressions();
    }

    function compensatePeriod(uint adCompensatePeriod) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyBwallet, "Unauthorized party.");
        require(!adImpressionStatus, "Invalid compensate period.");

        adCompensateNoticeDate = block.timestamp;
        adCompensatePeriod = adCompensatePeriod;

        emit compensate_period();
    }

    function compensateImpressions() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyAwallet, "Unauthorized party.");
        require(block.timestamp <= adCompensateNoticeDate + adCompensatePeriod, "Invalid compensate impressions.");

        adImpressionStatus = true;
        adCompensateFinishDate = block.timestamp;

        emit compensate_impressions();
    }

    function useIntellectualProperty(bool IPUsageCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyAwallet || msg.sender == partyBwallet, "Unauthorized party.");
        require(!IPUsageCheck, "Invalid intellectual property usage.");

        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";

        currentState = State.violated;
        emit use_intellectual_property();
        emit StateTransition(State.active, State.violated);
    }

    function brandInfringement(bool brandInfringement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyAwallet || msg.sender == partyBwallet, "Unauthorized party.");
        require((block.timestamp >= endDate || block.timestamp >= terminationDate) && brandInfringement, "Invalid brand infringement.");

        infringementStatus = true;

        currentState = State.violated;
        emit brand_infringement();
        emit StateTransition(State.active, State.violated);
    }
}

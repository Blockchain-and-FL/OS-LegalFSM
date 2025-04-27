pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated }
    State public currentState;

    address public partyA;
    address public partyB;
    uint public executionDate;
    uint public endDate;
    uint public nextPriceIncreaseDate;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public adCompensateNoticeDate;
    uint public adCompensateFinishDate;
    bool public partyASigned;
    bool public partyBSigned;
    bool public isRenewed;
    bool public isTerminated;
    bool public transferStatus;
    bool public infringementStatus;
    bool public adImpressionStatus;
    string public violationDetails;
    uint[] public prices;
    uint public priceIncreaseLimit;
    string public IPRights;

    constructor() {
        partyA = payable(address("Women.com"));
        partyB = payable(address("eDiets"));
        partyASigned = false;
        partyBSigned = false;
        executionDate = 946684800; // 2000-05-22
        endDate = executionDate + 2 * 365 days;
        isRenewed = false;
        nextPriceIncreaseDate = executionDate + 60 days;
        adCompensateNoticeDate = 0;
        adCompensateFinishDate = 0;
        adImpressionStatus = true;
        violationDetails = "";
        prices = [10000];
        priceIncreaseLimit = 20;
        IPRights = "Women.com";
        transferStatus = false;
        infringementStatus = false;
        currentState = State.draft;
    }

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

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            endDate = executionDate + 2 * 365 days;
            nextPriceIncreaseDate = executionDate + 60 days;
        }
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
        currentState = State.active;
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated, "Invalid state transition.");
        isRenewed = true;
        endDate += 12 * 30 days;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < endDate - 60 days, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0 && block.timestamp < endDate, "Invalid state transition.");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
        currentState = State.terminated;
    }

    function breachAdvertisement(bool competitorAdvertisement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(competitorAdvertisement, "Competitor advertisement is false.");
        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        emit breach_advertisement();
        emit StateTransition(State.active, State.violated);
        currentState = State.violated;
    }

    function transferContract(bool controlChange, bool isCompetitor, address transferParty) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(controlChange && !isCompetitor, "Invalid state transition.");
        transferStatus = true;
        partyA = transferParty;
        emit transfer_contract();
    }

    function adjustPayment(uint price) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > nextPriceIncreaseDate, "Payment time not reached.");
        require((price - prices[prices.length - 1]) / prices[prices.length - 1] * 100 <= priceIncreaseLimit, "Price increase exceeds limit.");
        prices.push(price);
        nextPriceIncreaseDate += 365 days;
        emit adjust_payment();
    }

    function guaranteeImpressions(uint adImpressions) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(adImpressions < 13000000, "Impressions guarantee not met.");
        adImpressionStatus = false;
        emit guarantee_impressions();
    }

    function compensatePeriod(uint adCompensatePeriod) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(!adImpressionStatus, "Impressions guarantee met.");
        adCompensateNoticeDate = block.timestamp;
        adCompensatePeriod = adCompensatePeriod;
        emit compensate_period();
    }

    function compensateImpressions() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp < adCompensateNoticeDate + adCompensatePeriod, "Compensation period passed.");
        adImpressionStatus = true;
        adCompensateFinishDate = block.timestamp;
        emit compensate_impressions();
    }

    function useIntellectualProperty(bool IPUsageCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!IPUsageCheck, "IP usage is within contract scope.");
        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        emit use_intellectual_property();
        emit StateTransition(State.active, State.violated);
        currentState = State.violated;
    }

    function brandInfringement(bool brandInfringement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require((block.timestamp > endDate || block.timestamp > terminationDate) && brandInfringement, "Invalid state transition.");
        infringementStatus = true;
        emit brand_infringement();
        emit StateTransition(State.active, State.violated);
        currentState = State.violated;
    }
}

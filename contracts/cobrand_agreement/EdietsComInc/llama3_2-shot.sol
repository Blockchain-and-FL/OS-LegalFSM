pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated }
    State public currentState;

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
    string public IPRights;
    bool public transferStatus;
    bool public infringementStatus;

    constructor() {
        partyA = payable(address(uint160(uint256(keccak256(abi.encodePacked("Women.com"))))));
        partyB = payable(address(uint160(uint256(keccak256(abi.encodePacked("eDiets"))))));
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
        prices.push(10000);
        priceIncreaseLimit = 20;
        IPRights = "Women.com";
        transferStatus = false;
        infringementStatus = false;
        currentState = State.draft;
    }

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
            currentState = State.active;
            emit sign_agreement();
            emit StateTransition(State.draft, State.active);
        }
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= endDate && !isTerminated, "Invalid state transition.");
        isRenewed = true;
        endDate += renewPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Invalid state transition.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Invalid state transition.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function breachAdvertisement(bool competitorAdvertisement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(competitorAdvertisement, "No competitor advertisement reported.");
        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        currentState = State.violated;
        emit breach_advertisement();
        emit StateTransition(State.active, State.violated);
    }

    function transferContract(bool controlChange, bool isCompetitor, address transferParty) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(controlChange && !isCompetitor, "Invalid state transition.");
        transferStatus = true;
        if (msg.sender == partyA) {
            partyA = transferParty;
        } else {
            partyB = transferParty;
        }
        emit transfer_contract();
    }

    function adjustPayment(uint price) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp >= nextPriceIncreaseDate, "Invalid state transition.");
        require((price - prices[prices.length - 1]) / prices[prices.length - 1] <= priceIncreaseLimit, "Price increase exceeds limit.");
        prices.push(price);
        nextPriceIncreaseDate += 365 days;
        emit adjust_payment();
    }

    function guaranteeImpressions(uint adImpressions) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(adImpressions < 13000000, "Invalid state transition.");
        adImpressionStatus = false;
        emit guarantee_impressions();
    }

    function compensatePeriod(uint adCompensatePeriod) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(!adImpressionStatus, "Invalid state transition.");
        adCompensateNoticeDate = block.timestamp;
        adCompensatePeriod = adCompensatePeriod;
        emit compensate_period();
    }

    function compensateImpressions() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp >= adCompensateNoticeDate && block.timestamp <= adCompensateNoticeDate + adCompensatePeriod, "Invalid state transition.");
        adImpressionStatus = true;
        adCompensateFinishDate = block.timestamp;
        emit compensate_impressions();
    }

    function useIntellectualProperty(bool IPUsageCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!IPUsageCheck, "Invalid state transition.");
        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        currentState = State.violated;
        emit use_intellectual_property();
        emit StateTransition(State.active, State.violated);
    }

    function brandInfringement(bool brandInfringement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require((block.timestamp >= endDate || block.timestamp >= terminationDate) && brandInfringement, "Invalid state transition.");
        infringementStatus = true;
        currentState = State.violated;
        emit brand_infringement();
        emit StateTransition(State.active, State.violated);
    }
}

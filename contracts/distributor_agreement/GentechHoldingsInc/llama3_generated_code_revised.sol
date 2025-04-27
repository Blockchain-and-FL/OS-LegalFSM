pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, expired, terminated, violated, completed }
    State public currentState;

    address public partyA;
    address public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint public executionDate;
    uint public effectivePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public renewDate;
    uint public endDate;
    uint public violatedDate;
    uint public renewNoticeDate;
    bool public isRenewed;
    uint public renewNoticePeriod;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    bool public exclusiveDistribution;
    uint public priceAdjustmentNoticePeriod;
    uint[] public priceEachYear;
    uint public priceIncreaseLimit;
    bool public minimumPriceGuarantee;
    string public intellectualPropertyRights;
    uint public productDefectNoticePeriod;
    uint public receiveProductDate;
    bool public defectiveReported;
    uint public nextPriceIncreaseDate;

    event sign_agreement();
    event check_agreement_expiration();
    event renew_notice();
    event first_year_price(uint price);
    event request_price_adjustment(uint price);
    event breach_exclusive_distribution();
    event receive_products();
    event report_defective_products();
    event process_defective_products();
    event dispute_intellectual_property();
    event provide_termination_notice();
    event terminate_agreement();
    event StateTransition(State from, State to);

    constructor() {
        partyAName = "B & C General Warehouse Corporation LLC";
        partyBName = "Distributor";
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        effectivePeriod = 3 * 365 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        renewDate = 0;
        endDate = 0;
        violatedDate = 0;
        renewNoticeDate = 0;
        isRenewed = false;
        renewNoticePeriod = 90 days;
        renewPeriod = 3 * 365 days;
        terminationNoticePeriod = 90 days;
        exclusiveDistribution = true;
        priceAdjustmentNoticePeriod = 90 days;
        // priceEachYear = [];
        priceIncreaseLimit = 5;
        minimumPriceGuarantee = true;
        intellectualPropertyRights = partyAName;
        productDefectNoticePeriod = 7 days;
        receiveProductDate = 0;
        defectiveReported = false;
        nextPriceIncreaseDate = 0;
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
            endDate = executionDate + effectivePeriod;
            nextPriceIncreaseDate = executionDate + 365 days;
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function checkAgreementExpiration() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= executionDate + effectivePeriod && !isRenewed, "Invalid guard.");
        terminationDate = block.timestamp;
        currentState = State.expired;
        emit check_agreement_expiration();
        emit StateTransition(State.active, State.expired);
    }

    function renewNotice() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= endDate - renewNoticePeriod, "Invalid guard.");
        renewNoticeDate = block.timestamp;
        endDate += renewPeriod;
        isRenewed = true;
        currentState = State.active;
        emit renew_notice();
        emit StateTransition(State.active, State.active);
    }

    function firstYearPrice(uint price) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp >= executionDate + 365 days && priceEachYear.length == 0, "Invalid guard.");
        priceEachYear.push(price);
        currentState = State.active;
        emit first_year_price(price);
        emit StateTransition(State.active, State.active);
    }

    function requestPriceAdjustment(uint price) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp <= nextPriceIncreaseDate - priceAdjustmentNoticePeriod, "Invalid guard.");
        require(priceEachYear.length > 0 && (price - priceEachYear[priceEachYear.length - 1]) / priceEachYear[priceEachYear.length - 1] <= priceIncreaseLimit, "Invalid guard.");
        nextPriceIncreaseDate += 365 days;
        priceEachYear.push(price);
        currentState = State.active;
        emit request_price_adjustment(price);
        emit StateTransition(State.active, State.active);
    }

    function breachExclusiveDistribution(bool exclusiveDistributionValue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(!exclusiveDistributionValue, "Invalid guard.");
        violatedDate = block.timestamp;
        currentState = State.violated;
        emit breach_exclusive_distribution();
        emit StateTransition(State.active, State.violated);
    }

    function receiveProducts() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        receiveProductDate = block.timestamp;
        currentState = State.active;
        emit receive_products();
        emit StateTransition(State.active, State.active);
    }

    function reportDefectiveProducts() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= receiveProductDate + productDefectNoticePeriod, "Invalid guard.");
        defectiveReported = true;
        receiveProductDate = 0;
        currentState = State.active;
        emit report_defective_products();
        emit StateTransition(State.active, State.active);
    }

    function processDefectiveProducts() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(defectiveReported, "Invalid guard.");
        defectiveReported = false;
        currentState = State.active;
        emit process_defective_products();
        emit StateTransition(State.active, State.active);
    }

    function disputeIntellectualProperty(string memory intellectualPropertyRightsValue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        // require(intellectualPropertyRightsValue != intellectualPropertyRights, "Invalid guard.");
        require(keccak256(bytes(intellectualPropertyRights)) != keccak256(bytes(partyAName)), "Intellectual property rights disputed");

        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit dispute_intellectual_property();
        emit StateTransition(State.active, State.terminated);
    }

    function provideTerminationNotice() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        terminationNoticeDate = block.timestamp;
        currentState = State.active;
        emit provide_termination_notice();
        emit StateTransition(State.active, State.active);
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Invalid guard.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }
}

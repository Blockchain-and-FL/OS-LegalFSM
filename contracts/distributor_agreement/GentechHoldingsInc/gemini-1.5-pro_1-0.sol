pragma solidity ^0.8.0;

contract DistributionAgreement {

    enum State { draft, active, expired, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }
    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public terminationNoticeDate;
    uint256 public violatedDate;
    uint256 public renewNoticeDate;
    bool public isRenewed;
    uint256 public nextPriceIncreaseDate;
    uint256 public receiveProductDate;
    bool public defectiveReported;



    uint256 public constant effectivePeriod = 3 * 365 days;
    uint256 public constant renewNoticePeriod = 90 days;
    uint256 public constant renewPeriod = 3 * 365 days;
    uint256 public constant terminationNoticePeriod = 90 days;
    bool public constant exclusiveDistribution = true;
    uint256 public constant priceAdjustmentNoticePeriod = 90 days;
    uint256[] public priceEachYear;
    uint256 public constant priceIncreaseLimit = 5 * 10000 / 100; //5% represented as basis points (10000)
    bool public constant minimumPriceGuarantee = true;
    string public intellectualPropertyRights;
    uint256 public constant productDefectNoticePeriod = 7 days;



    event StateTransition(State from, State to);
    event sign_agreement();
    event check_agreement_expiration();
    event renew_notice();
    event request_price_adjustment();
    event first_year_price();
    event breach_exclusive_distribution();
    event receive_products();
    event report_defective_products();
    event process_defective_products();
    event dispute_intellectual_property();
    event provide_termination_notice();
    event terminate_agreement();


    constructor(address payable _partyA, address payable _partyB) {
        partyA.name = "B & C General Warehouse Corporation LLC";
        partyB.name = "Distributor";
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
        intellectualPropertyRights = partyA.name;
        currentState = State.draft;
    }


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
            nextPriceIncreaseDate = executionDate + 365 days;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function checkAgreementExpiration() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate && !isRenewed, "Agreement not expired.");

        terminationDate = block.timestamp;
        currentState = State.expired;
        emit check_agreement_expiration();
        emit StateTransition(State.active, State.expired);

    }

    function renewNotice() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < endDate - renewNoticePeriod, "Too late for renewal notice.");

        renewNoticeDate = block.timestamp;
        endDate = endDate + renewPeriod;
        isRenewed = true;
        emit renew_notice();
    }

    function setFirstYearPrice(uint256 firstYearPrice) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp >= executionDate + 365 days , "Not time for First Year Price.");
         require(priceEachYear.length == 0, "Price already set.");


        priceEachYear.push(firstYearPrice);
        emit first_year_price();
    }



    function requestPriceAdjustment(uint256 price) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp >= nextPriceIncreaseDate - priceAdjustmentNoticePeriod, "Too early for price adjustment.");

        if (priceEachYear.length > 0) {
            uint256 lastYearPrice = priceEachYear[priceEachYear.length - 1];
            require(price <= lastYearPrice + (lastYearPrice * priceIncreaseLimit) / 10000, "Price increase exceeds limit.");
        }

        nextPriceIncreaseDate = nextPriceIncreaseDate + 365 days;
        priceEachYear.push(price);
        emit request_price_adjustment();
    }



    function breachExclusiveDistribution(bool _exclusiveDistribution) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!_exclusiveDistribution, "Distribution is exclusive.");

        violatedDate = block.timestamp;
        currentState = State.violated;
        emit breach_exclusive_distribution();
        emit StateTransition(State.active, State.violated);

    }

    function receiveProducts() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        receiveProductDate = block.timestamp;
        emit receive_products();

    }


    function reportDefectiveProducts() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= receiveProductDate + productDefectNoticePeriod, "Too late to report defects.");


        defectiveReported = true;
        receiveProductDate = 0; // Reset receiveProductDate
        emit report_defective_products();

    }



    function processDefectiveProducts() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(defectiveReported, "No defective products reported.");

        defectiveReported = false;
        emit process_defective_products();
    }


    uint256 public terminationDate; // Store the termination date


    function disputeIntellectualProperty(string memory _intellectualPropertyRights) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(keccak256(bytes(_intellectualPropertyRights)) != keccak256(bytes(intellectualPropertyRights)), "Intellectual property rights match.");

        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit dispute_intellectual_property();
        emit StateTransition(State.active, State.terminated);
    }


    function provideTerminationNotice() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        terminationNoticeDate = block.timestamp;
        emit provide_termination_notice();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination notice period not yet passed.");

        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }


     function safeTransfer(address payable _to, uint256 _amount) internal { // Placeholder function, no actual transfer logic implemented
        // Implement secure transfer logic here, e.g., using a re-entrancy guard
         (bool sent, ) = _to.call{value: _amount}("");
         require(sent, "Failed to send Ether");
    }
}
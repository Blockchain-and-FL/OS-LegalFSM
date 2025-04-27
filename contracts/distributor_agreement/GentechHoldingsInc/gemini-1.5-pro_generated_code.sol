pragma solidity ^0.8.0;

contract DistributionAgreement {

    enum State { draft, active, expired, terminated, violated }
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
    uint256 public renewNoticeDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public violatedDate;
    uint256 public receiveProductDate;
    uint256 public nextPriceIncreaseDate;


    uint256 public constant effectivePeriod = 3 * 365 days;
    uint256 public constant renewNoticePeriod = 90 days;
    uint256 public constant renewPeriod = 3 * 365 days;
    uint256 public constant terminationNoticePeriod = 90 days;
    bool public exclusiveDistribution;
    uint256 public constant priceAdjustmentNoticePeriod = 90 days;
    uint256[] public priceEachYear;
    uint256 public constant priceIncreaseLimit = 5 * 10**16; // 5% in basis points (10000 = 100%)
    bool public minimumPriceGuarantee;
    string public intellectualPropertyRights;
    uint256 public constant productDefectNoticePeriod = 7 days;
    bool public isRenewed;
    bool public defectiveReported;


    constructor(address _partyA, address _partyB) {
        partyA.name = "B & C General Warehouse Corporation LLC";
        partyB.name = "Distributor";
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
        executionDate = block.timestamp; //Placeholder. updated after both parties sign. 
        exclusiveDistribution = true;
        minimumPriceGuarantee = true;
        intellectualPropertyRights = partyA.name;
        currentState = State.draft;
    }

    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Unauthorized: Not Party A");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized: Not Party B");
        _;
    }

    modifier eitherParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized: Neither Party A or B");
        _;
    }

    modifier inState(State _state) {
        require(currentState == _state, "Invalid state transition");
        _;
    }



    event StateTransition(State from, State to);
    event sign_agreement();
    event check_agreement_expiration();
    event renew_notice();
    event first_year_price(uint256 price);
    event request_price_adjustment(uint256 price);
    event breach_exclusive_distribution();
    event receive_products();
    event report_defective_products();
    event process_defective_products();
    event dispute_intellectual_property();
    event provide_termination_notice();
    event terminate_agreement();
    


    function signAgreement() eitherParty inState(State.draft) public {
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

    function checkAgreementExpiration() public inState(State.active) {
        require(block.timestamp > endDate && !isRenewed, "Agreement is still active");
        terminationDate = block.timestamp;
        currentState = State.expired;
        emit check_agreement_expiration();
        emit StateTransition(State.active, State.expired);

    }

 function renewNotice() onlyPartyB inState(State.active) public {
        require(block.timestamp < endDate - renewNoticePeriod, "Too late for renewal notice.");

        renewNoticeDate = block.timestamp;
        endDate = endDate + renewPeriod;
        isRenewed = true;

        emit renew_notice();

    }

   function firstYearPrice(uint256 _price) onlyPartyA inState(State.active) public {
        require(block.timestamp >= executionDate + 365 days, "Not time yet for first year price.");
        require(priceEachYear.length == 0, "First year price already set.");

        priceEachYear.push(_price);

        emit first_year_price(_price);
    }

    function requestPriceAdjustment(uint256 _price) onlyPartyA inState(State.active) public {
        require(block.timestamp >= nextPriceIncreaseDate - priceAdjustmentNoticePeriod && block.timestamp <= nextPriceIncreaseDate, "Outside price adjustment window.");
       if(priceEachYear.length > 0){
           uint256 lastYearPrice = priceEachYear[priceEachYear.length - 1];
           require(_price <= lastYearPrice + (lastYearPrice * priceIncreaseLimit) / 10**18, "Price increase exceeds limit.");
       }

        nextPriceIncreaseDate += 365 days;
        priceEachYear.push(_price);

        emit request_price_adjustment(_price);
    }



    function breachExclusiveDistribution(bool _exclusiveDistribution) onlyPartyA inState(State.active) public {
        require(!_exclusiveDistribution, "Exclusive distribution not breached.");

        violatedDate = block.timestamp;
        currentState = State.violated;
        emit breach_exclusive_distribution();
         emit StateTransition(State.active, State.violated);

    }



    function receiveProducts() onlyPartyB inState(State.active) public {
        receiveProductDate = block.timestamp;
        emit receive_products();

    }

    function reportDefectiveProducts() onlyPartyB inState(State.active) public {
        require(block.timestamp <= receiveProductDate + productDefectNoticePeriod, "Defect report window passed.");
        defectiveReported = true;
        receiveProductDate = 0; // Reset receive date 

        emit report_defective_products();

    }

    function processDefectiveProducts() onlyPartyA inState(State.active) public {
        require(defectiveReported, "No defective products reported.");

        defectiveReported = false;
        emit process_defective_products();
    }


    function disputeIntellectualProperty(string memory _intellectualPropertyRights) onlyPartyB inState(State.active) public {
        require(keccak256(bytes(_intellectualPropertyRights)) != keccak256(bytes(intellectualPropertyRights)), "Intellectual property rights not disputed.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit dispute_intellectual_property();
         emit StateTransition(State.active, State.terminated);

    }



    function provideTerminationNotice() eitherParty inState(State.active) public {
        terminationNoticeDate = block.timestamp;
        emit provide_termination_notice();

    }

    function terminateAgreement() inState(State.active) public {
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination notice period not passed.");

        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
         emit StateTransition(State.active, State.terminated);
    }

}
pragma solidity ^0.8.0;

contract DistributionAgreement {

    enum State { Draft, Active, Expired, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        bool signed;
    }
    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public effectivePeriod = 3 * 365 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public renewDate;
    uint256 public endDate;
    uint256 public violatedDate;
    uint256 public renewNoticeDate;
    bool public isRenewed;
    uint256 public renewNoticePeriod = 90 days;
    uint256 public renewPeriod = 3 * 365 days;
    uint256 public terminationNoticePeriod = 90 days;

    bool public exclusiveDistribution;

    uint256 public priceAdjustmentNoticePeriod = 90 days;
    uint256[] public priceEachYear;
    uint256 public priceIncreaseLimit = 5 * 10**16; // 5% in basis points (100% = 10**18)
    bool public minimumPriceGuarantee;
    string public intellectualPropertyRights;

    uint256 public productDefectNoticePeriod = 7 days;
    uint256 public receiveProductDate;
    bool public defectiveReported;
    uint256 public nextPriceIncreaseDate;



    constructor() {
        partyA.name = "B & C General Warehouse Corporation LLC";
        partyB.name = "Distributor";
        exclusiveDistribution = true;
        intellectualPropertyRights = partyA.name;
        currentState = State.Draft;
    }

    modifier onlyPartyA() {
        require(msg.sender == address(this), "Only partyA"); // Placeholder, replace with actual partyA address verification
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == address(this), "Only partyB"); // Placeholder, replace with actual partyB address verification
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == address(this) || msg.sender == address(this), "Only either party");// Placeholder, replace with actual party verification
        _;
    }



    //Events
    event AgreementSigned();
    event AgreementExpirationChecked();
    event RenewNoticeProvided();
    event FirstYearPriceSet();
    event PriceAdjustmentRequested();
    event ExclusiveDistributionBreached();
    event ProductsReceived();
    event DefectiveProductsReported();
    event DefectiveProductsProcessed();
    event IntellectualPropertyDisputed();
    event TerminationNoticeProvided();
    event AgreementTerminated();


    function signAgreement() external onlyEitherParty {
        require(currentState == State.Draft, "Invalid state");

        if (msg.sender == address(this)) { // Replace with actual partyA address verification
            partyA.signed = true;
        } else {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextPriceIncreaseDate = executionDate + 365 days;
            currentState = State.Active;
            emit AgreementSigned();
        }
    }


    function checkAgreementExpiration() external {
        require(currentState == State.Active, "Invalid state");
        require(block.timestamp > executionDate + effectivePeriod && !isRenewed, "Conditions not met");

        terminationDate = block.timestamp;
        currentState = State.Expired;
        emit AgreementExpirationChecked();
    }


    function renewNotice() external onlyPartyB {
        require(currentState == State.Active, "Invalid state");
        require(block.timestamp < endDate - renewNoticePeriod, "Conditions not met");

        renewNoticeDate = block.timestamp;
        endDate = endDate + renewPeriod;
        isRenewed = true;
        emit RenewNoticeProvided();

    }

    function firstYearPrice(uint256 _firstYearPrice) external onlyPartyA {
        require(currentState == State.Active, "Invalid state");
        require(block.timestamp > executionDate + 365 days && priceEachYear.length == 0, "Conditions not met");

        priceEachYear.push(_firstYearPrice);
        emit FirstYearPriceSet();
    }


    function requestPriceAdjustment(uint256 _price) external onlyPartyA{
        require(currentState == State.Active, "Invalid state");
        require(block.timestamp < nextPriceIncreaseDate + priceAdjustmentNoticePeriod && block.timestamp > nextPriceIncreaseDate - priceAdjustmentNoticePeriod, "Not within price adjustment period");
        if (priceEachYear.length > 0) {
             require((_price - priceEachYear[priceEachYear.length-1]) * 10**18 / priceEachYear[priceEachYear.length-1] <= priceIncreaseLimit, "Price increase exceeds limit");

        }

        nextPriceIncreaseDate = nextPriceIncreaseDate + 365 days;
        priceEachYear.push(_price);
        emit PriceAdjustmentRequested();

    }

    function breachExclusiveDistribution() external onlyPartyA {
        require(currentState == State.Active, "Invalid state");
        require(!exclusiveDistribution, "Not a breach");
        violatedDate = block.timestamp;
        currentState = State.Violated;
        emit ExclusiveDistributionBreached();
    }


    function receiveProducts() external onlyPartyB {
        require(currentState == State.Active, "Invalid state");
        receiveProductDate = block.timestamp;
        emit ProductsReceived();
    }

    function reportDefectiveProducts() external onlyPartyB {
        require(currentState == State.Active, "Invalid state");
        require(block.timestamp < receiveProductDate + productDefectNoticePeriod, "Outside defect reporting period");

        defectiveReported = true;
        receiveProductDate = 0; // Reset receive date 
        emit DefectiveProductsReported();
    }


    function processDefectiveProducts() external onlyPartyA {
        require(currentState == State.Active, "Invalid state");
        require(defectiveReported, "No defective products reported");
        defectiveReported = false;
        emit DefectiveProductsProcessed();
    }


    function disputeIntellectualProperty(string memory _intellectualPropertyRights) external onlyPartyB {
        require(currentState == State.Active, "Invalid state");
        require(keccak256(bytes(_intellectualPropertyRights)) != keccak256(bytes(partyA.name)), "Intellectual property rights not disputed");

        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit IntellectualPropertyDisputed();
    }


    function provideTerminationNotice() external onlyEitherParty {
        require(currentState == State.Active, "Invalid state");

        terminationNoticeDate = block.timestamp;
        emit TerminationNoticeProvided();
    }




    function terminateAgreement() external {
        require(currentState == State.Active, "Invalid state");
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination notice period not over");

        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit AgreementTerminated();

    }
}
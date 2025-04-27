// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Expired, Violated, Terminated }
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
    bool public isRenewed = false;
    uint256 public renewNoticePeriod = 90 days;
    uint256 public renewPeriod = 3 * 365 days;
    uint256 public terminationNoticePeriod = 90 days;
    bool public exclusiveDistribution = true;
    uint256 public priceAdjustmentNoticePeriod = 90 days;
    uint256[] public priceEachYear;
    uint256 public priceIncreaseLimit = 5;
    bool public minimumPriceGuarantee = true;
    string public intellectualPropertyRights;
    uint256 public productDefectNoticePeriod = 7 days;
    uint256 public receiveProductDate;
    bool public defectiveReported;
    uint256 public nextPriceIncreaseDate;

    event AgreementSigned(address indexed actor);
    event PriceAdjusted(uint256 price);
    event ProductsReceived(address indexed actor);
    event DefectiveProductsReported();
    event TerminationNoticeProvided(address indexed actor);
    event AgreementTerminated();
    event AgreementExpired();
    event DisputeIntellectualProperty();
    event ExclusiveDistributionBreached();

    modifier onlyState(State _state) {
        require(currentState == _state, "Invalid state.");
        _;
    }

    modifier onlyActor(Party storage _party) {
        require(msg.sender == address(_party), "Invalid actor.");
        _;
    }

    modifier requiresSigning {
        require(partyA.signed && partyB.signed, "Both parties need to sign.");
        _;
    }

    constructor() {
        partyA = Party("B & C General Warehouse Corporation LLC", false);
        partyB = Party("Distributor", false);

        currentState = State.Draft;
    }

    function signAgreement() external onlyState(State.Draft) {
        if(msg.sender == address(this)) { // Simulating contract as either party for tests
            if(!partyA.signed && keccak256(abi.encodePacked(partyA.name)) == keccak256(abi.encodePacked("B & C General Warehouse Corporation LLC"))) {
                partyA.signed = true;
                emit AgreementSigned(msg.sender);
            }
            if(!partyB.signed && keccak256(abi.encodePacked(partyB.name)) == keccak256(abi.encodePacked("Distributor"))) {
                partyB.signed = true;
                emit AgreementSigned(msg.sender);
            }
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextPriceIncreaseDate = executionDate + 365 days;
            currentState = State.Active;
        }
    }

    function checkAgreementExpiration() external onlyState(State.Active) requiresSigning {
        require(block.timestamp >= executionDate + effectivePeriod && !isRenewed, "Agreement not expired yet.");
        terminationDate = block.timestamp;
        currentState = State.Expired;
        emit AgreementExpired();
    }

    function renewNotice() external onlyState(State.Active) requiresSigning onlyActor(partyB) {
        require(block.timestamp <= endDate - renewNoticePeriod, "Renewal notice period has passed.");
        renewNoticeDate = block.timestamp;
        endDate += renewPeriod;
        isRenewed = true;
    }

    function firstYearPrice(uint256 _firstYearPrice) external onlyState(State.Active) requiresSigning onlyActor(partyA) {
        require(priceEachYear.length == 0 && block.timestamp >= executionDate + 365 days, "First year pricing conditions not met.");
        priceEachYear.push(_firstYearPrice);
    }

    function requestPriceAdjustment(uint256 _price) external onlyState(State.Active) requiresSigning onlyActor(partyA) {
        require(block.timestamp <= nextPriceIncreaseDate - priceAdjustmentNoticePeriod, "Price adjustment period has ended.");
        if(priceEachYear.length > 0) {
            require((_price - priceEachYear[priceEachYear.length - 1]) <= (priceEachYear[priceEachYear.length - 1] * priceIncreaseLimit / 100), "Price increase limit exceeded.");
        }

        nextPriceIncreaseDate += 365 days;
        priceEachYear.push(_price);
        emit PriceAdjusted(_price);
    }

    function breachExclusiveDistribution(bool _exclusiveDistribution) external onlyState(State.Active) onlyActor(partyA) {
        require(!_exclusiveDistribution, "Exclusive distribution not breached.");
        violatedDate = block.timestamp;
        currentState = State.Violated;
        emit ExclusiveDistributionBreached();
    }

    function receiveProducts() external onlyState(State.Active) onlyActor(partyB) {
        receiveProductDate = block.timestamp;
        emit ProductsReceived(msg.sender);
    }

    function reportDefectiveProducts() external onlyState(State.Active) onlyActor(partyB) {
        require(block.timestamp <= receiveProductDate + productDefectNoticePeriod, "Not within product defect notice period.");
        defectiveReported = true;
        receiveProductDate = 0;
        emit DefectiveProductsReported();
    }

    function processDefectiveProducts() external onlyState(State.Active) onlyActor(partyA) {
        require(defectiveReported, "No defective products reported.");
        defectiveReported = false;
    }

    function disputeIntellectualProperty(string calldata _intellectualPropertyRights) external onlyState(State.Active) onlyActor(partyB) {
        require(keccak256(abi.encodePacked(_intellectualPropertyRights)) != keccak256(abi.encodePacked(intellectualPropertyRights)), "Intellectual property rights not disputed.");
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit DisputeIntellectualProperty();
    }

    function provideTerminationNotice() external onlyState(State.Active) {
        terminationNoticeDate = block.timestamp;
        emit TerminationNoticeProvided(msg.sender);
    }

    function terminateAgreement() external onlyState(State.Active) requiresSigning {
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination notice period not over.");
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit AgreementTerminated();
    }
}

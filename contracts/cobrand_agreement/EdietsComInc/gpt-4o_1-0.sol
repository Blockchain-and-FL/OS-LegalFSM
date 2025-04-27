// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA = Party("Women.com", address(0), false);
    Party public partyB = Party("eDiets", address(0), false);

    uint256 public executionDate = 0;
    uint256 public effectivePeriod = 2 * 365 days;
    uint256 public renewPeriod = 12 * 30 days;
    uint256 public terminationNoticePeriod = 60 days;
    uint256 public terminationNoticeDate = 0;
    uint256 public terminationDate = 0;
    uint256 public endDate = 0;
    uint256 public nextPriceIncreaseDate = 0;
    uint256 public adCompensateNoticeDate = 0;
    uint256 public adCompensateFinishDate = 0;
    uint256 public violationDate = 0;
    string public violationDetails = "";
    bool public isRenewed = false;
    bool public isTerminated = false;
    bool public adImpressionStatus = true;
    bool public transferStatus = false;
    bool public infringementStatus = false;
    uint256 public adCompensatePeriod = 0;
    uint256[] public prices = [10000];
    uint256 public priceIncreaseLimit = 20;
    address public IPRights = address(0);

    event SignAgreement();
    event ContractRenewalCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event BreachAdvertisement();
    event TransferContract();
    event AdjustPayment();
    event GuaranteeImpressions();
    event CompensatePeriod();
    event CompensateImpressions();
    event UseIntellectualProperty();
    event BrandInfringement();
    event StateTransition(State from, State to);

    modifier onlyEitherParty() {
        require(
            msg.sender == partyA.wallet || msg.sender == partyB.wallet,
            "Unauthorized party."
        );
        _;
    }

    constructor(address _partyAWallet, address _partyBWallet) {
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        currentState = State.draft;
    }

    function signAgreement() public onlyEitherParty {
        require(currentState == State.draft, "Invalid state transition.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextPriceIncreaseDate = executionDate + 60 days;
            currentState = State.active;
            emit SignAgreement();
            emit StateTransition(State.draft, State.active);
        }
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate, "Contract not expired.");
        require(!isTerminated, "Contract is terminated.");

        isRenewed = true;
        endDate = endDate + renewPeriod;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Too late for termination notice.");

        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate, "Contract already expired.");
        require(terminationNoticeDate != 0, "No termination notice date set.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit TerminateAgreement();
        emit StateTransition(State.active, State.terminated);
    }

    function breachAdvertisement(bool competitorAdvertisement) public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(competitorAdvertisement, "No competing advertisement.");

        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        currentState = State.violated;
        emit BreachAdvertisement();
        emit StateTransition(State.active, State.violated);
    }

    function transferContract(bool controlChange, bool isCompetitor, address transferParty) public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(controlChange, "Control change is false.");
        require(!isCompetitor, "Transfer to competitor.");

        transferStatus = true;
        if (msg.sender == partyA.wallet) {
            partyA.wallet = transferParty;
        } else if (msg.sender == partyB.wallet) {
            partyB.wallet = transferParty;
        }
        emit TransferContract();
    }

    function adjustPayment(uint256 price) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized action.");
        require(block.timestamp > nextPriceIncreaseDate, "Too early for price adjustment.");
        require(
            price <= (prices[prices.length - 1] * (100 + priceIncreaseLimit)) / 100,
            "Price increase exceeds limit."
        );

        prices.push(price);
        nextPriceIncreaseDate = nextPriceIncreaseDate + 365 days;
        emit AdjustPayment();
    }

    function guaranteeImpressions(uint256 adImpressions) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized action.");
        require(adImpressions < 13000000, "Impressions guarantee met.");

        adImpressionStatus = false;
        emit GuaranteeImpressions();
    }

    function compensatePeriod(uint256 adCompensatePeriod) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized action.");
        require(!adImpressionStatus, "Ad impression status is true.");

        adCompensateNoticeDate = block.timestamp;
        adCompensatePeriod = adCompensatePeriod;
        emit CompensatePeriod();
    }

    function compensateImpressions() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized action.");
        require(
            block.timestamp <= adCompensateNoticeDate + adCompensatePeriod,
            "Outside compensation period."
        );

        adImpressionStatus = true;
        adCompensateFinishDate = block.timestamp;
        emit CompensateImpressions();
    }

    function useIntellectualProperty(bool IPUsageCheck) public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(!IPUsageCheck, "IP usage is within scope.");

        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        currentState = State.violated;
        emit UseIntellectualProperty();
        emit StateTransition(State.active, State.violated);
    }

    function brandInfringement(bool brandInfringement) public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(
            (block.timestamp > endDate || block.timestamp > terminationDate) && brandInfringement,
            "Brand infringement condition not met."
        );

        infringementStatus = true;
        currentState = State.violated;
        emit BrandInfringement();
        emit StateTransition(State.active, State.violated);
    }
}

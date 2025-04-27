pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    uint private executionDate;
    uint private effectivePeriod;
    bool private isRenewed;
    uint private renewPeriod;
    uint private terminationNoticePeriod;
    uint private terminationNoticeDate;
    uint private terminationDate;
    uint private nextPriceIncreaseDate;
    uint private adCompensateNoticeDate;
    uint private adCompensateFinishDate;
    bool private adImpressionStatus;
    string private violationDetails;
    uint private violationDate;
    bool private isTerminated;
    uint private adCompensatePeriod;
    uint[] private prices;
    uint private priceIncreaseLimit;
    address private IPRights;
    bool private transferStatus;
    bool private infringementStatus;

    // Events
    event SignAgreement(address party);
    event ContractRenewal();
    event NotifyTermination();
    event TerminateAgreement();
    event BreachAdvertisement(string details);
    event TransferContract(address newParty);
    event AdjustPayment(uint newPrice);
    event GuaranteeImpressions(bool status);
    event CompensatePeriod(uint period);
    event CompensateImpressions();
    event UseIntellectualProperty(string details);
    event BrandInfringement();

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only party A can call this function");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only party B can call this function");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only either party can call this function");
        _;
    }

    // Constructor
    constructor() {
        partyA = address(0x5B38Da6a701c568545dCfcB03FcB875f56beddC4);
        partyB = address(0x5B38Da6a701c568545dCfcB03FcB875f56beddC4);
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        effectivePeriod = 2 * 365 days;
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
        prices = [10000];
        priceIncreaseLimit = 20;
        IPRights = partyA;
        transferStatus = false;
        infringementStatus = false;
    }

    // On draft state
    function signAgreement() public {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            uint endDate = executionDate + effectivePeriod;
            nextPriceIncreaseDate = executionDate + 60 days;
            emit SignAgreement(msg.sender);
        }
    }

    // On active state
    function contractRenewalCheck() public {
        if (block.timestamp > executionDate + effectivePeriod && !isTerminated) {
            isRenewed = true;
            executionDate += renewPeriod;
            emit ContractRenewal();
        }
    }

    function notifyTermination() public onlyEitherParty {
        if (block.timestamp < executionDate + effectivePeriod - terminationNoticePeriod) {
            terminationNoticeDate = block.timestamp;
            emit NotifyTermination();
        }
    }

    function terminateAgreement() public onlyEitherParty {
        if (block.timestamp < executionDate + effectivePeriod && terminationNoticeDate != 0) {
            terminationDate = block.timestamp;
            isTerminated = true;
            emit TerminateAgreement();
        }
    }

    function breachAdvertisement(bool competitorAdvertisement) public onlyEitherParty {
        if (competitorAdvertisement) {
            violationDate = block.timestamp;
            violationDetails = "Advertising on competing platform";
            emit BreachAdvertisement(violationDetails);
        }
    }

    function transferContract(bool controlChange, bool isCompetitor, address transferParty) public onlyEitherParty {
        if (controlChange && !isCompetitor) {
            transferStatus = true;
            partyA = transferParty;
            emit TransferContract(transferParty);
        }
    }

    function adjustPayment(uint price) public onlyPartyA {
        if (block.timestamp > nextPriceIncreaseDate && (price - prices[prices.length - 1]) / prices[prices.length - 1] * 100 <= priceIncreaseLimit) {
            prices.push(price);
            nextPriceIncreaseDate += 365 days;
            emit AdjustPayment(price);
        }
    }

    function guaranteeImpressions(uint adImpressions) public onlyPartyA {
        if (adImpressions < 13000000) {
            adImpressionStatus = false;
            emit GuaranteeImpressions(adImpressionStatus);
        }
    }

    function compensatePeriod(uint adCompensatePeriod) public onlyPartyB {
        if (!adImpressionStatus) {
            adCompensateNoticeDate = block.timestamp;
            adCompensatePeriod = adCompensatePeriod;
            emit CompensatePeriod(adCompensatePeriod);
        }
    }

    function compensateImpressions() public onlyPartyA {
        if (block.timestamp > adCompensateNoticeDate + adCompensatePeriod) {
            adImpressionStatus = true;
            adCompensateFinishDate = block.timestamp;
            emit CompensateImpressions();
        }
    }

    function useIntellectualProperty(bool IPUsageCheck) public onlyEitherParty {
        if (!IPUsageCheck) {
            violationDate = block.timestamp;
            violationDetails = "IP usage is out of contract scope.";
            emit UseIntellectualProperty(violationDetails);
        }
    }

    function brandInfringement(bool brandInfringement) public onlyEitherParty {
        if ((block.timestamp > executionDate + effectivePeriod || block.timestamp > terminationDate) && brandInfringement) {
            infringementStatus = true;
            emit BrandInfringement();
        }
    }
}

pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private supplier;
    address private buyer;
    bool private supplierSigned;
    bool private buyerSigned;
    uint private executionDate;
    uint private contractEndDate;
    uint private renewalTerm;
    uint private terminationNoticePeriod;
    uint private terminationNoticeDate;
    uint private terminationDate;
    bool private isTerminated;
    bool private isRenewed;
    uint private deliveryNoticePeriod;
    uint private currentPrice;
    uint private nextPriceNegotiationDate;
    uint private priceIncreaseLimit;
    bool private exclusiveSupply;
    bool private exclusivePurchase;
    string private governingLaw;
    uint private deliveryPhase; // 0: not_initiated, 1: in_transit, 2: delivered, 3: rejected, 4: accepted, 5: finalized
    bool private isRejected;
    bool private refundProcessed;
    uint private rejectionDate;
    uint private violationDate;
    bool private liabilityStatus;
    uint private damage;

    // Events
    event SignAgreement(address actor);
    event ContractRenewalCheck();
    event NotifyTermination(uint terminationNoticeDate);
    event TerminateAgreement(uint terminationDate);
    event AdjustPricing(uint newPrice);
    event InitiateDelivery(address actor, uint shipmentDetails);
    event ConfirmDelivery(address actor, bool deliveryConfirmation);
    event ProductQualityCheck(address actor, bool qualityTestResult);
    event RejectProduct(address actor, string rejectionReason);
    event ProcessRefund();
    event FinalizeAcceptance();
    event BreachExclusivity(address actor, bool breachDetected);
    event LiabilityClaim(address actor, uint damageType, uint damage);

    // Modifiers
    modifier onlySupplier() {
        require(msg.sender == supplier, "Only supplier can call this function");
        _;
    }

    modifier onlyBuyer() {
        require(msg.sender == buyer, "Only buyer can call this function");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == supplier || msg.sender == buyer, "Only either party can call this function");
        _;
    }

    // Constructor
    constructor() {
        supplier = address("Cremer Oleo GmbH & Co KG");
        buyer = address("Ultragenyx Pharmaceutical Inc.");
        supplierSigned = false;
        buyerSigned = false;
        executionDate = 1353369600; // 2012-11-19
        renewalTerm = 2 * 365 days;
        terminationNoticePeriod = 90 days;
        governingLaw = "Federal Republic of Germany";
        exclusiveSupply = true;
        exclusivePurchase = true;
        deliveryNoticePeriod = 5 days;
        priceIncreaseLimit = 10;
    }

    // Functions
    function signAgreement() public onlyEitherParty {
        if (msg.sender == supplier) {
            supplierSigned = true;
        } else {
            buyerSigned = true;
        }
        if (supplierSigned && buyerSigned) {
            executionDate = block.timestamp;
            contractEndDate = executionDate + 3 * 365 days;
            currentPrice = 100; // initialize with first negotiated price
            nextPriceNegotiationDate = executionDate + 365 days;
            emit SignAgreement(msg.sender);
        }
    }

    function contractRenewalCheck() public {
        if (block.timestamp > contractEndDate && !isTerminated) {
            isRenewed = true;
            contractEndDate += renewalTerm;
            emit ContractRenewalCheck();
        }
    }

    function notifyTermination() public onlyEitherParty {
        if (block.timestamp < contractEndDate - terminationNoticePeriod && !isTerminated) {
            terminationNoticeDate = block.timestamp;
            emit NotifyTermination(terminationNoticeDate);
        }
    }

    function terminateAgreement() public onlyEitherParty {
        if (block.timestamp < contractEndDate && terminationNoticeDate != 0) {
            terminationDate = block.timestamp;
            isTerminated = true;
            emit TerminateAgreement(terminationDate);
        }
    }

    function adjustPricing(uint newPrice) public onlyEitherParty {
        if (block.timestamp > nextPriceNegotiationDate && (newPrice - currentPrice) / currentPrice <= priceIncreaseLimit) {
            currentPrice = newPrice;
            nextPriceNegotiationDate += 365 days;
            emit AdjustPricing(newPrice);
        }
    }

    function initiateDelivery(uint shipmentDetails) public onlySupplier {
        if (deliveryPhase == 0) {
            deliveryPhase = 1;
            emit InitiateDelivery(msg.sender, shipmentDetails);
        }
    }

    function confirmDelivery(bool deliveryConfirmation) public onlyBuyer {
        if (deliveryPhase == 1 && deliveryConfirmation) {
            deliveryPhase = 2;
            emit ConfirmDelivery(msg.sender, deliveryConfirmation);
        }
    }

    function productQualityCheck(bool qualityTestResult) public onlyBuyer {
        if (deliveryPhase == 2 && block.timestamp < deliveryNoticePeriod + executionDate) {
            if (!qualityTestResult) {
                deliveryPhase = 3;
            } else {
                deliveryPhase = 4;
            }
            emit ProductQualityCheck(msg.sender, qualityTestResult);
        }
    }

    function rejectProduct(string memory rejectionReason) public onlyBuyer {
        if (deliveryPhase == 3 && bytes(rejectionReason).length > 0) {
            rejectionDate = block.timestamp;
            isRejected = true;
            emit RejectProduct(msg.sender, rejectionReason);
        }
    }

    function processRefund() public onlySupplier {
        if (isRejected) {
            refundProcessed = true;
            deliveryPhase = 5;
            emit ProcessRefund();
        }
    }

    function finalizeAcceptance() public onlyBuyer {
        if (deliveryPhase == 4) {
            deliveryPhase = 5;
            emit FinalizeAcceptance();
        }
    }

    function breachExclusivity(bool breachDetected) public onlyEitherParty {
        if (breachDetected) {
            violationDate = block.timestamp;
            emit BreachExclusivity(msg.sender, breachDetected);
        }
    }

    function liabilityClaim(uint damageType, uint damageAmount) public onlyEitherParty {
        if (damageType != 0 && damageType != 1 && damageType != 2) {
            liabilityStatus = true;
            damage = damageAmount;
            emit LiabilityClaim(msg.sender, damageType, damageAmount);
        }
    }
}

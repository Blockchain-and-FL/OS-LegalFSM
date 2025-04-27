pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, disputed, violated, completed }
    State public currentState;

    address public partyA;
    address public partyB;

    string public supplierName;
    string public buyerName;

    bool public supplierSigned;
    bool public buyerSigned;

    uint public executionDate;
    uint public contractEndDate;
    uint public initialTerm;
    uint public renewalTerm;
    uint public terminationNoticePeriod;
    uint public nextPriceNegotiationDate;
    uint public deliveryNoticePeriod;

    bool public isTerminated;
    bool public isRenewed;

    uint public currentPrice;
    uint public priceIncreaseLimit;

    bool public exclusiveSupply;
    bool public exclusivePurchase;

    string public governingLaw;

    uint public terminationNoticeDate;
    uint public terminationDate;

    uint public deliveryPhase; // 0: not_initiated, 1: in_transit, 2: delivered, 3: rejected, 4: accepted, 5: finalized
    uint public shipmentDetails;
    bool public deliveryConfirmation;
    uint public deliveryDate;

    bool public isRejected;
    uint public rejectionDate;
    bool public refundProcessed;

    bool public liabilityStatus;
    uint public damage;

    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event adjust_pricing(uint newPrice);
    event initiate_delivery(uint shipmentDetails);
    event confirm_delivery(bool deliveryConfirmation);
    event product_quality_check(bool qualityTestResult);
    event reject_product(string rejectionReason);
    event process_refund();
    event finalize_acceptance();
    event breach_exclusivity(bool breachDetected);
    event liability_claim(uint damageType, uint damage);
    event StateTransition(State from, State to);

    constructor() {
        supplierName = "Cremer Oleo GmbH & Co KG";
        buyerName = "Ultragenyx Pharmaceutical Inc.";
        supplierSigned = false;
        buyerSigned = false;
        executionDate = 1353369600; // 2012-11-19
        initialTerm = 3 * 365 days;
        renewalTerm = 2 * 365 days;
        terminationNoticePeriod = 90 days;
        nextPriceNegotiationDate = executionDate + 365 days;
        deliveryNoticePeriod = 5 days;
        currentPrice = 0;
        priceIncreaseLimit = 10;
        exclusiveSupply = true;
        exclusivePurchase = true;
        governingLaw = "Federal Republic of Germany";
        currentState = State.draft;
    }

    function signAgreement(uint256 price, uint256 newDeliveryNoticePeriod) public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            supplierSigned = true;
        } else {
            buyerSigned = true;
        }
        if (supplierSigned && buyerSigned) {
            executionDate = block.timestamp;
            contractEndDate = executionDate + initialTerm;
            currentPrice = price;
            deliveryNoticePeriod = newDeliveryNoticePeriod;
            // currentPrice = 100; // initialize with first negotiated price
            // deliveryNoticePeriod = 5 days; // initialize with parameter value
            nextPriceNegotiationDate = executionDate + 365 days;
        }
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
        currentState = State.active;
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > contractEndDate && !isTerminated, "Invalid state transition.");
        isRenewed = true;
        contractEndDate += renewalTerm;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < contractEndDate - terminationNoticePeriod, "Invalid state transition.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < contractEndDate && terminationNoticeDate != 0, "Invalid state transition.");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
        currentState = State.terminated;
    }

    function adjustPricing(uint newPrice) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > nextPriceNegotiationDate, "Invalid state transition.");
        require((newPrice - currentPrice) / currentPrice <= priceIncreaseLimit / 100, "Price increase exceeds limit.");
        currentPrice = newPrice;
        nextPriceNegotiationDate += 365 days;
        emit adjust_pricing(newPrice);
    }

    function initiateDelivery(uint shipmentDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(deliveryPhase == 0, "Invalid state transition.");
        deliveryPhase = 1;
        shipmentDetails = shipmentDetails;
        emit initiate_delivery(shipmentDetails);
    }

    function confirmDelivery(bool deliveryConfirmation) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(deliveryPhase == 1 && deliveryConfirmation, "Invalid state transition.");
        deliveryPhase = 2;
        deliveryDate = block.timestamp;
        emit confirm_delivery(deliveryConfirmation);
    }

    function productQualityCheck(bool qualityTestResult) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(deliveryPhase == 2 && block.timestamp < deliveryDate + deliveryNoticePeriod, "Invalid state transition.");
        if (!qualityTestResult) {
            deliveryPhase = 3;
        } else {
            deliveryPhase = 4;
        }
        emit product_quality_check(qualityTestResult);
    }

    function rejectProduct(string memory rejectionReason) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(deliveryPhase == 3 && bytes(rejectionReason).length > 0, "Invalid state transition.");
        rejectionDate = block.timestamp;
        isRejected = true;
        emit reject_product(rejectionReason);
    }

    function processRefund() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(isRejected, "Invalid state transition.");
        refundProcessed = true;
        deliveryPhase = 5;
        emit process_refund();
    }

    function finalizeAcceptance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(deliveryPhase == 4, "Invalid state transition.");
        deliveryPhase = 5;
        emit finalize_acceptance();
    }

    function breachExclusivity(bool breachDetected) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(breachDetected, "Invalid state transition.");
        emit breach_exclusivity(breachDetected);
        emit StateTransition(State.active, State.violated);
        currentState = State.violated;
    }

    function liabilityClaim(uint damageType, uint damage) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(damageType != 0, "Invalid state transition.");
        liabilityStatus = true;
        damage = damage;
        emit liability_claim(damageType, damage);
        emit StateTransition(State.active, State.disputed);
        currentState = State.disputed;
    }
}

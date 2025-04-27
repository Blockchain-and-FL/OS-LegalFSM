pragma solidity ^0.8.0;

contract SupplyContract {

    enum State { draft, active, terminated, disputed, violated }
    State public currentState;

    enum DeliveryPhase { not_initiated, in_transit, delivered, rejected, accepted, finalized, resolved }
    DeliveryPhase public deliveryPhase;

    struct Party {
        string name;
        address wallet;
    }
    Party public supplier;
    Party public buyer;

    bool public supplierSigned;
    bool public buyerSigned;
    uint256 public executionDate;
    uint256 public initialTerm;
    uint256 public renewalTerm;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public isRenewed;
    uint256 public deliveryNoticePeriod;
    uint256 public currentPrice;
    uint256 public nextPriceNegotiationDate;
    uint256 public priceIncreaseLimit;
    bool public exclusiveSupply;
    bool public exclusivePurchase;
    string public governingLaw;
    uint256 public contractEndDate;
    uint256 public deliveryDate;
    bool public isRejected;
    bool public refundProcessed;
    uint256 public rejectionDate;
    bool public liabilityStatus;
    uint256 public damage;
    uint256 public violationDate;


    constructor(address _supplierWallet, address _buyerWallet) {
        supplier.name = "Cremer Oleo GmbH & Co KG";
        buyer.name = "Ultragenyx Pharmaceutical Inc.";
        supplier.wallet = _supplierWallet;
        buyer.wallet = _buyerWallet;
        initialTerm = 3 * 365 days;
        renewalTerm = 2 * 365 days;
        terminationNoticePeriod = 90 days;
        priceIncreaseLimit = 10 * 10**16; // 10% represented as 0.1 * 10**18
        exclusiveSupply = true;
        exclusivePurchase = true;
        governingLaw = "Federal Republic of Germany";
        currentState = State.draft;
    }

    event StateTransition(State from, State to);
    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event adjust_pricing();
    event initiate_delivery(bytes shipmentDetails);
    event confirm_delivery();
    event product_quality_check();
    event reject_product(string rejectionReason);
    event process_refund();
    event finalize_acceptance();
    event breach_exclusivity(bytes breachDetails);
    event liability_claim(string damageType);
    event make_payment();



    function signAgreement(uint256 _initialPrice, uint256 _deliveryNoticePeriod) public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == supplier.wallet) {
            supplierSigned = true;
        } else if (msg.sender == buyer.wallet) {
            buyerSigned = true;
        } else {
            revert("Unauthorized party.");
        }

        if (supplierSigned && buyerSigned) {
            executionDate = block.timestamp;
            contractEndDate = executionDate + initialTerm;
            currentPrice = _initialPrice;
            deliveryNoticePeriod = _deliveryNoticePeriod;
            nextPriceNegotiationDate = executionDate + 365 days;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= contractEndDate && !isTerminated, "Renewal conditions not met.");
        isRenewed = true;
        contractEndDate = contractEndDate + renewalTerm;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= contractEndDate - terminationNoticePeriod, "Too late for termination notice.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= contractEndDate && terminationNoticeDate != 0, "Termination conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function adjustPricing(uint256 newPrice) public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= nextPriceNegotiationDate, "Too early for price adjustment.");
        // Assuming last year's price is stored and accessible. Placeholder for demonstration.
        // require((newPrice - currentPrice) * 10**18 / currentPrice <= priceIncreaseLimit, "Price increase exceeds limit.");
        nextPriceNegotiationDate = nextPriceNegotiationDate + 365 days;
        currentPrice = newPrice;
        emit adjust_pricing();
    }


    function initiateDelivery(bytes calldata shipmentDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == buyer.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.not_initiated, "Invalid delivery phase.");
        deliveryPhase = DeliveryPhase.in_transit;
        emit initiate_delivery(shipmentDetails);
    }

    function confirmDelivery(bool deliveryConfirmation) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == supplier.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.in_transit && deliveryConfirmation, "Invalid delivery phase or confirmation.");
        deliveryPhase = DeliveryPhase.delivered;
        deliveryDate = block.timestamp;
        emit confirm_delivery();
    }


    function productQualityCheck(bool qualityTestResult) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == supplier.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.delivered && block.timestamp <= deliveryDate + deliveryNoticePeriod, "Invalid delivery phase or timeframe.");
        if (!qualityTestResult) {
            deliveryPhase = DeliveryPhase.rejected;
        } else {
            deliveryPhase = DeliveryPhase.accepted;
        }
        emit product_quality_check();
    }

    function rejectProduct(string calldata rejectionReason) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == supplier.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.rejected , "Invalid delivery phase."); //Simplified rejectionReason check
        rejectionDate = block.timestamp;
        isRejected = true;
        // Placeholder for notification to partyA.
        emit reject_product(rejectionReason);
    }

    function processRefund() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == buyer.wallet, "Unauthorized party.");
        require(isRejected, "Product not rejected.");
        refundProcessed = true;
        deliveryPhase = DeliveryPhase.resolved;
        emit process_refund();
    }


    function finalizeAcceptance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == supplier.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.accepted, "Invalid delivery phase.");
        deliveryPhase = DeliveryPhase.finalized;
        emit finalize_acceptance();
    }

    function breachExclusivity(bytes calldata breachDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        // require(breachDetected, "No breach detected."); // No breachDetected variable in the FSM definition
        violationDate = block.timestamp;
        currentState = State.violated;
        emit breach_exclusivity(breachDetails);
        emit StateTransition(State.active, State.violated);
    }

    function liabilityClaim(string calldata damageType, uint256 _damage) public {
        require(currentState == State.active, "Invalid state transition.");
        // Placeholder for damage type check (e.g., no indirect losses).
        liabilityStatus = true;
        damage = _damage;
        currentState = State.disputed;
        emit liability_claim(damageType);
        emit StateTransition(State.active, State.disputed);
    }



    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}
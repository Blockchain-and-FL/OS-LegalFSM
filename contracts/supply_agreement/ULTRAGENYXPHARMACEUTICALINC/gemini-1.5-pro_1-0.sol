pragma solidity ^0.8.0;

contract SupplyAgreement {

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
    uint256 public contractEndDate;
    uint256 public initialTerm = 3 * 365 days;
    uint256 public renewalTerm = 2 * 365 days;
    uint256 public terminationNoticePeriod = 90 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public isRenewed;
    uint256 public deliveryNoticePeriod;
    uint256 public currentPrice;
    uint256 public nextPriceNegotiationDate;
    uint256 public priceIncreaseLimit = 10 * 10**16; // 10% represented as a fixed-point number
    bool public exclusiveSupply;
    bool public exclusivePurchase;
    string public governingLaw;


    bool public isRejected;
    bool public refundProcessed;
    // Additional variables for claims, breaches, etc.
    bool public liabilityStatus;
    uint256 public damage;
    string public breachDetails;
    uint256 public violationDate;
    bytes public rejectionReason;
    bytes public shipmentDetails;
    uint256 public deliveryDate;

    event StateTransition(State from, State to);
    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event adjust_pricing();
    event initiate_delivery();
    event confirm_delivery();
    event product_quality_check();
    event reject_product();
    event process_refund();
    event finalize_acceptance();
    event breach_exclusivity();
    event liability_claim();
    event make_payment(); // Added for completeness



    constructor(address _supplierWallet, address _buyerWallet) {
        supplier.name = "Cremer Oleo GmbH & Co KG";
        buyer.name = "Ultragenyx Pharmaceutical Inc.";
        supplier.wallet = _supplierWallet;
        buyer.wallet = _buyerWallet;
        currentState = State.draft;
        governingLaw = "Federal Republic of Germany";

        exclusivePurchase = true;
        exclusiveSupply = true;

    }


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
            emit sign_agreement();
        }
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

         if (!(msg.sender == supplier.wallet || msg.sender == buyer.wallet)) {
            revert("Unauthorized party.");
        }

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= contractEndDate && terminationNoticeDate != 0 ,"Invalid termination");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function adjustPricing(uint256 newPrice) public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= nextPriceNegotiationDate, "Too early for price adjustment.");
        // Assuming last year's price is currentPrice - Need a way to store previous price
         if (!(msg.sender == supplier.wallet || msg.sender == buyer.wallet)) {
            revert("Unauthorized party.");
        }
        require((newPrice - currentPrice) * 10**18 / currentPrice <= priceIncreaseLimit, "Price increase exceeds limit.");


        nextPriceNegotiationDate = nextPriceNegotiationDate + 365 days;
        currentPrice = newPrice;
        emit adjust_pricing();
    }

    function initiateDelivery(bytes memory _shipmentDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == supplier.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.not_initiated, "Delivery already initiated.");

        deliveryPhase = DeliveryPhase.in_transit;
        shipmentDetails = _shipmentDetails;
        emit initiate_delivery();
    }

    function confirmDelivery(bool deliveryConfirmation) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == buyer.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.in_transit && deliveryConfirmation, "Invalid confirmation.");

        deliveryPhase = DeliveryPhase.delivered;
        deliveryDate = block.timestamp;
        emit confirm_delivery();
    }

    function productQualityCheck(bool qualityTestResult) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == buyer.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.delivered && block.timestamp <= deliveryDate + deliveryNoticePeriod, "Invalid quality check time.");

        if (!qualityTestResult) {
            deliveryPhase = DeliveryPhase.rejected;
        } else {
            deliveryPhase = DeliveryPhase.accepted;
        }
        emit product_quality_check();
    }

    function rejectProduct(bytes memory _rejectionReason) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == buyer.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.rejected , "Product not in rejected state."); //Simplified Validity Check

        // Placeholder for notification to supplier
        rejectionReason = _rejectionReason;

        isRejected = true;

        emit reject_product();
    }

    function processRefund() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == supplier.wallet, "Unauthorized party.");
        require(isRejected, "Product not rejected.");

        refundProcessed = true;
        deliveryPhase = DeliveryPhase.resolved;
        emit process_refund();
    }

    function finalizeAcceptance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == buyer.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.accepted, "Product not accepted.");

        deliveryPhase = DeliveryPhase.finalized;
        emit finalize_acceptance();
    }


    function breachExclusivity(bool breachDetected) public {
        require(currentState == State.active, "Invalid state transition.");
         if (!(msg.sender == supplier.wallet || msg.sender == buyer.wallet)) {
            revert("Unauthorized party.");
        }
        require(breachDetected, "No breach detected.");

        // Placeholder for recording breach details
        violationDate = block.timestamp;

        currentState = State.violated;

        emit breach_exclusivity();
         emit StateTransition(State.active, State.violated);
    }


    function liabilityClaim(string memory damageType, uint256 _damage) public {
        require(currentState == State.active, "Invalid state transition.");
         if (!(msg.sender == supplier.wallet || msg.sender == buyer.wallet)) {
            revert("Unauthorized party.");
        }
       //Simplified check for indirect damages.
        require(keccak256(bytes(damageType)) != keccak256(bytes("indirect loss")) && keccak256(bytes(damageType)) != keccak256(bytes("loss of profit")) && keccak256(bytes(damageType)) != keccak256(bytes("goodwill")), "Invalid damage type.");


        liabilityStatus = true;
        damage = _damage; // Placeholder for damage calculation
        currentState = State.disputed;

        emit liability_claim();
        emit StateTransition(State.active, State.disputed);

    }

    function safeTransfer(address payable _to, uint256 _amount) internal {
      (bool success, ) = _to.call{value: _amount}("");
       require(success, "Transfer failed.");

    }



}
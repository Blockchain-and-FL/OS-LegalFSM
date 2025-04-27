// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    // Parties
    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public supplier;
    Party public buyer;
    
    // State Enum
    enum State { Draft, Active, Terminated, Disputed, Violated }
    State public currentState;

    // Time and Date
    uint256 public executionDate;
    uint256 public contractEndDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public nextPriceNegotiationDate;
    uint256 public deliveryDate;
    uint256 public rejectionDate;

    // Contract Terms
    uint256 constant initialTerm = 3 * 365 days;
    uint256 constant renewalTerm = 2 * 365 days;
    uint256 constant terminationNoticePeriod = 90 days;
    uint256 constant deliveryNoticePeriod = 5 days;
    uint256 public currentPrice;
    uint256 constant priceIncreaseLimit = 10; // percent
    bool public isTerminated = false;
    bool public isRenewed = false;
    bool public isRejected = false;
    bool public refundProcessed = false;

    // Delivery Phase
    enum DeliveryPhase { Not_Initiated, In_Transit, Delivered, Rejected, Accepted, Finalized, Resolved }
    DeliveryPhase public deliveryPhase;

    // Events
    event SignAgreement();
    event StateTransition(State previousState, State newState);
    event ContractRenewalCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event AdjustPricing();
    event InitiateDelivery();
    event ConfirmDelivery();
    event ProductQualityCheck();
    event RejectProduct();
    event ProcessRefund();
    event FinalizeAcceptance();
    event BreachExclusivity();
    event LiabilityClaim();

    // Constructor
    constructor(address _supplierWallet, address _buyerWallet) {
        supplier = Party({
            name: "Cremer Oleo GmbH & Co KG",
            wallet: _supplierWallet,
            signed: false
        });

        buyer = Party({
            name: "Ultragenyx Pharmaceutical Inc.",
            wallet: _buyerWallet,
            signed: false
        });

        currentState = State.Draft;
        deliveryPhase = DeliveryPhase.Not_Initiated;
    }

    // Modify state based on received events

    // Draft state transitions
    function signAgreement(uint256 firstNegotiatedPrice, uint256 newDeliveryNoticePeriod) public {
        require(currentState == State.Draft, "Invalid state transition.");
        require(msg.sender == supplier.wallet || msg.sender == buyer.wallet, "Unauthorized party.");

        if (msg.sender == supplier.wallet) {
            supplier.signed = true;
        }
        if (msg.sender == buyer.wallet) {
            buyer.signed = true;
        }

        if (supplier.signed && buyer.signed) {
            executionDate = block.timestamp;
            contractEndDate = executionDate + initialTerm;
            currentPrice = firstNegotiatedPrice;
            terminationNoticeDate = 0;
            noticePeriod = newDeliveryNoticePeriod; 
            nextPriceNegotiationDate = executionDate + 365 days;
            currentState = State.Active;
            emit SignAgreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    // Active state transitions
    function contractRenewalCheck() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > contractEndDate && !isTerminated, "Cannot renew contract.");

        isRenewed = true;
        contractEndDate += renewalTerm;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == supplier.wallet || msg.sender == buyer.wallet, "Unauthorized party.");
        require(block.timestamp <= contractEndDate - terminationNoticePeriod, "Notice period has passed.");

        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= contractEndDate && terminationNoticeDate != 0, "Cannot terminate contract.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function adjustPricing(uint256 newPrice) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == supplier.wallet || msg.sender == buyer.wallet, "Unauthorized party.");
        require(block.timestamp > nextPriceNegotiationDate, "Cannot adjust price before negotiation date.");
        require((newPrice * 100) / currentPrice <= 100 + priceIncreaseLimit, "Price increase exceeds limit.");

        currentPrice = newPrice;
        nextPriceNegotiationDate += 365 days;
        emit AdjustPricing();
    }

    function initiateDelivery() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == supplier.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.Not_Initiated, "Delivery already initiated.");

        deliveryPhase = DeliveryPhase.In_Transit;
        emit InitiateDelivery();
    }

    function confirmDelivery(bool deliveryConfirmation) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == buyer.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.In_Transit && deliveryConfirmation, "Cannot confirm delivery.");

        deliveryPhase = DeliveryPhase.Delivered;
        deliveryDate = block.timestamp;
        emit ConfirmDelivery();
    }

    function productQualityCheck(bool qualityTestResult) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == buyer.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.Delivered && block.timestamp <= deliveryDate + deliveryNoticePeriod, "Cannot check product quality.");

        if (!qualityTestResult) {
            deliveryPhase = DeliveryPhase.Rejected;
        } else {
            deliveryPhase = DeliveryPhase.Accepted;
        }
        emit ProductQualityCheck();
    }

    function rejectProduct(string calldata rejectionReason) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == buyer.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.Rejected, "Product is not rejected.");

        rejectionDate = block.timestamp;
        isRejected = true;
        emit RejectProduct();
        // Notify via any implementation not shown here
    }

    function processRefund() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == supplier.wallet, "Unauthorized party.");
        require(isRejected, "Product is not rejected for refund.");

        refundProcessed = true;
        deliveryPhase = DeliveryPhase.Resolved;
        emit ProcessRefund();
    }

    function finalizeAcceptance() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == buyer.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.Accepted, "Cannot finalize acceptance.");

        deliveryPhase = DeliveryPhase.Finalized;
        emit FinalizeAcceptance();
    }

    function breachExclusivity(bool breachDetected, string calldata breachDetails) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == supplier.wallet || msg.sender == buyer.wallet, "Unauthorized party.");
        require(breachDetected, "No breach detected.");

        // Record breach details
        currentState = State.Violated;
        emit BreachExclusivity();
        emit StateTransition(State.Active, State.Violated);
    }

    function liabilityClaim(string calldata damageType, uint256 damage) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == supplier.wallet || msg.sender == buyer.wallet, "Unauthorized party.");
        require(keccak256(bytes(damageType)) != keccak256(bytes("indirect loss")) &&
                keccak256(bytes(damageType)) != keccak256(bytes("loss of profit")) &&
                keccak256(bytes(damageType)) != keccak256(bytes("goodwill")), "Invalid damage type.");

        // Record liability status and calculate damage
        currentState = State.Disputed;
        emit LiabilityClaim();
        emit StateTransition(State.Active, State.Disputed);
    }
}
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract CommercialContract {
    // State variables
    enum State { Draft, Active, Terminated, Disputed, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }
    
    Party public supplier = Party("Cremer Oleo GmbH & Co KG", msg.sender, false);  // Example address for supplier
    Party public buyer = Party("Ultragenyx Pharmaceutical Inc.", 0x5B38Da6a701c568545dCfcB03FcB875f56beddC4, false);  // Example address for buyer

    uint256 public executionDate = 1353283200; // Timestamp for 2012-11-19
    uint256 public initialTerm = 3 * 365 days;
    uint256 public renewalTerm = 2 * 365 days;
    uint256 public terminationNoticePeriod = 90 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated = false;
    bool public isRenewed = false;
    uint256 public deliveryNoticePeriod;
    uint256 public currentPrice;
    uint256 public nextPriceNegotiationDate;
    uint256 public contractEndDate;
    uint256 public deliveryDate;
    uint256 public rejectionDate;
    bool public isRejected = false;
    bool public refundProcessed = false;
    bool public liabilityStatus = false;
    string public deliveryPhase = "not_initiated";
    uint256 public priceIncreaseLimit = 10; // 10%
    bool public exclusiveSupply = true;
    bool public exclusivePurchase = true;
    string public governingLaw = "Federal Republic of Germany";
    
    // Modifiers for access control
    modifier onlySupplier() {
        require(msg.sender == supplier.wallet, "Only supplier can execute this function.");
        _;
    }

    modifier onlyBuyer() {
        require(msg.sender == buyer.wallet, "Only buyer can execute this function.");
        _;
    }

    modifier eitherParty() {
        require(msg.sender == supplier.wallet || msg.sender == buyer.wallet, "Unauthorized party.");
        _;
    }
    
    // Events
    event SignAgreement();
    event StateTransition(State from, State to);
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

    constructor() {
        currentState = State.Draft;
    }

    // FSM Transitions
    function signAgreement(uint256 price, uint256 newDeliveryNoticePeriod) public eitherParty {
        require(currentState == State.Draft, "Invalid state transition.");
        
        if (msg.sender == supplier.wallet) {
            supplier.signed = true;
        }
        if (msg.sender == buyer.wallet) {
            buyer.signed = true;
        }
        if (supplier.signed && buyer.signed) {
            executionDate = block.timestamp;
            contractEndDate = executionDate + initialTerm;
            currentPrice = price;
            deliveryNoticePeriod = newDeliveryNoticePeriod;
            nextPriceNegotiationDate = executionDate + 365 days;
            currentState = State.Active;

            emit SignAgreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck() public eitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > contractEndDate && !isTerminated, "Contract cannot be renewed yet.");

        isRenewed = true;
        contractEndDate += renewalTerm;

        emit ContractRenewalCheck();
    }

    function notifyTermination() public eitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < contractEndDate - terminationNoticePeriod, "Termination notice period has elapsed.");

        terminationNoticeDate = block.timestamp;

        emit NotifyTermination();
    }

    function terminateAgreement() public eitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < contractEndDate && terminationNoticeDate != 0, "Termination conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;

        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function adjustPricing(uint256 newPrice) public eitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > nextPriceNegotiationDate, "It's not time for price negotiation yet.");
        require(newPrice <= currentPrice * (100 + priceIncreaseLimit) / 100, "Price increase exceeds limit.");

        nextPriceNegotiationDate += 365 days;
        currentPrice = newPrice;

        emit AdjustPricing();
    }

    function initiateDelivery(string memory shipmentDetails) public onlySupplier {
        require(currentState == State.Active, "Invalid state transition.");
        require(keccak256(bytes(deliveryPhase)) == keccak256("not_initiated"), "Delivery phase mismatch.");

        deliveryPhase = "in_transit";

        emit InitiateDelivery();
    }

    function confirmDelivery(bool deliveryConfirmation) public onlyBuyer {
        require(currentState == State.Active, "Invalid state transition.");
        require(keccak256(bytes(deliveryPhase)) == keccak256("in_transit"), "Delivery phase mismatch.");
        require(deliveryConfirmation, "Delivery confirmation failed.");

        deliveryPhase = "delivered";
        deliveryDate = block.timestamp;

        emit ConfirmDelivery();
    }

    function productQualityCheck(bool qualityTestResult) public onlyBuyer {
        require(currentState == State.Active, "Invalid state transition.");
        require(keccak256(bytes(deliveryPhase)) == keccak256("delivered"), "Delivery phase mismatch.");
        require(block.timestamp <= deliveryDate + deliveryNoticePeriod, "Delivery notice period has passed.");

        if (!qualityTestResult) {
            deliveryPhase = "rejected";
        } else {
            deliveryPhase = "accepted";
        }

        emit ProductQualityCheck();
    }

    function rejectProduct(string memory rejectionReason) public onlyBuyer {
        require(currentState == State.Active, "Invalid state transition.");
        require(keccak256(bytes(deliveryPhase)) == keccak256("rejected"), "Product rejection phase mismatch.");
        require(bytes(rejectionReason).length > 0, "Invalid rejection reason.");

        rejectionDate = block.timestamp;
        isRejected = true;

        emit RejectProduct();
    }

    function processRefund() public onlySupplier {
        require(currentState == State.Active, "Invalid state transition.");
        require(isRejected, "Refund process cannot start.");

        refundProcessed = true;
        deliveryPhase = "resolved";

        emit ProcessRefund();
    }

    function finalizeAcceptance() public onlyBuyer {
        require(currentState == State.Active, "Invalid state transition.");
        require(keccak256(bytes(deliveryPhase)) == keccak256("accepted"), "Acceptance phase mismatch.");

        deliveryPhase = "finalized";

        emit FinalizeAcceptance();
    }

    function breachExclusivity(bool breachDetected) public eitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(breachDetected, "No breach detected.");

        currentState = State.Violated;

        emit BreachExclusivity();
        emit StateTransition(State.Active, State.Violated);
    }

    function liabilityClaim(string memory damageType, uint256 damage) public eitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(
            keccak256(bytes(damageType)) != keccak256("indirect_loss") &&
            keccak256(bytes(damageType)) != keccak256("loss_of_profit") &&
            keccak256(bytes(damageType)) != keccak256("goodwill"),
            "Invalid damage type for claim."
        );

        liabilityStatus = true;

        emit LiabilityClaim();
    }
}

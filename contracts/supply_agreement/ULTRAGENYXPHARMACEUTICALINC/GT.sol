// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract SupplyAgreement {
    enum State {draft, active, terminated, disputed, violated}

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    State public currentState;
    Party public supplier;
    Party public buyer;
    bool public isTerminated;
    bool public isRenewed;
    uint256 public executionDate;
    uint256 public initialTerm;
    uint256 public renewalTerm;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public contractEndDate;
    uint256 public deliveryNoticePeriod;
    uint256 public currentPrice;
    uint256 public nextPriceNegotiationDate;
    uint256 public priceIncreaseLimit;
    bool public exclusiveSupply;
    bool public exclusivePurchase;
    string public governingLaw;

    enum DeliveryPhase {not_initiated, in_transit, delivered, rejected, accepted, resolved, finalized}
    DeliveryPhase public deliveryPhase;
    string public shipmentDetails;
    uint256 public deliveryDate;
    bool public qualityTestResult;
    uint256 public rejectionDate;
    bool public isRejected;
    bool public refundProcessed;
    bool public breachDetected;
    uint256 public violationDate;
    bool public liabilityStatus;
    uint256 public damage;
    string public damageType;

    event StateTransition(State indexed from, State indexed to);
    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event adjust_pricing(uint256 newPrice);
    event initiate_delivery(string shipmentDetails);
    event confirm_delivery(bool deliveryConfirmation);
    event product_quality_check(bool qualityTestResult);
    event reject_product(string rejectionReason);
    event process_refund();
    event finalize_acceptance();
    event breach_exclusivity(bool breachDetected);
    event liability_claim(string damageType, uint256 damage);

    modifier onlyParty() {
        require(
            msg.sender == supplier.wallet || msg.sender == buyer.wallet,
            "Unauthorized party."
        );
        _;
    }

    constructor(
        address payable _supplierWallet,
        address payable _buyerWallet,
        uint256 _firstNegotiatedPrice,
        uint256 _deliveryNoticePeriodInDays
    ) {
        supplier.name = "Cremer Oleo GmbH & Co KG";
        supplier.wallet = _supplierWallet;
        supplier.signed = false;
        buyer.name = "Ultragenyx Pharmaceutical Inc.";
        buyer.wallet = _buyerWallet;
        buyer.signed = false;
        initialTerm = 3 * 365 days;
        renewalTerm = 2 * 365 days;
        terminationNoticePeriod = 90 days;
        priceIncreaseLimit = 10;
        exclusiveSupply = true;
        exclusivePurchase = true;
        governingLaw = "Federal Republic of Germany";
        currentState = State.draft;

        currentPrice = _firstNegotiatedPrice;
        deliveryNoticePeriod = _deliveryNoticePeriodInDays * 1 days;

    }

    function signAgreement() public onlyParty {
        require(currentState == State.draft, "Invalid state transition.");

        if (msg.sender == supplier.wallet) {
            supplier.signed = true;
        } else if (msg.sender == buyer.wallet) {
            buyer.signed = true;
        }

        if (supplier.signed && buyer.signed) {
            executionDate = block.timestamp;
            contractEndDate = executionDate + initialTerm;
            nextPriceNegotiationDate = executionDate + 365 days;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= contractEndDate, "Contract is not yet due for renewal.");
        require(!isTerminated, "Contract has been terminated.");

        isRenewed = true;
        contractEndDate += renewalTerm;

        emit contract_renewal_check();
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= contractEndDate - terminationNoticePeriod, "Termination notice period has passed.");

        terminationNoticeDate = block.timestamp;

        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= contractEndDate, "Contract has already ended.");
        require(terminationNoticeDate != 0, "Termination has not been notified.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;

        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function adjustPricing(uint256 newPrice) public onlyParty {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= nextPriceNegotiationDate, "Price adjustment is not yet due.");

        uint256 increaseRate = (newPrice - currentPrice) * 100 / currentPrice;
        require(increaseRate <= priceIncreaseLimit, "Price increase exceeds the limit.");

        currentPrice = newPrice;
        nextPriceNegotiationDate += 365 days;

        emit adjust_pricing(newPrice);
    }

    function initiateDelivery(string memory _shipmentDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == buyer.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.not_initiated, "Delivery already initiated.");

        deliveryPhase = DeliveryPhase.in_transit;
        shipmentDetails = _shipmentDetails;

        emit initiate_delivery(_shipmentDetails);
    }

    function confirmDelivery(bool deliveryConfirmation) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == buyer.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.in_transit, "Delivery is not in transit.");
        require(deliveryConfirmation == true, "Delivery confirmation is false");

        deliveryPhase = DeliveryPhase.delivered;
        deliveryDate = block.timestamp;

        emit confirm_delivery(deliveryConfirmation);
    }

    function productQualityCheck(bool _qualityTestResult) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == buyer.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.delivered, "Delivery is not in the delivered phase.");
        require(block.timestamp <= deliveryDate + deliveryNoticePeriod, "Quality check period has passed.");

        qualityTestResult = _qualityTestResult;
        if (!qualityTestResult) {
            deliveryPhase = DeliveryPhase.rejected;
        } else {
            deliveryPhase = DeliveryPhase.accepted;
        }

        emit product_quality_check(_qualityTestResult);
    }

    function rejectProduct(string memory rejectionReason) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == buyer.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.rejected, "Product is not in the rejected phase.");
        require(bytes(rejectionReason).length > 0, "Rejection reason must be provided");
        rejectionDate = block.timestamp;
        isRejected = true;
        emit reject_product(rejectionReason);
    }

    function processRefund() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == supplier.wallet, "Unauthorized party.");
        require(isRejected, "Product has not been rejected.");
        refundProcessed = true;
        deliveryPhase = DeliveryPhase.resolved;
        emit process_refund();
    }

    function finalizeAcceptance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == buyer.wallet, "Unauthorized party.");
        require(deliveryPhase == DeliveryPhase.accepted, "Product has not been accepted.");
        deliveryPhase = DeliveryPhase.finalized;
        emit finalize_acceptance();
    }

    function breachExclusivity(bool _breachDetected) public onlyParty {
        require(currentState == State.active, "Invalid state transition.");
        require(_breachDetected, "Breach not detected.");

        breachDetected = _breachDetected;
        violationDate = block.timestamp;
        currentState = State.violated;

        emit breach_exclusivity(_breachDetected);
        emit StateTransition(State.active, State.violated);
    }

    function liabilityClaim(string memory _damageType, uint256 _damage) public onlyParty {
        require(currentState == State.active, "Invalid state transition.");
        require(
            keccak256(abi.encodePacked(_damageType)) != keccak256(abi.encodePacked("indirect loss")) &&
            keccak256(abi.encodePacked(_damageType)) != keccak256(abi.encodePacked("loss of profit")) &&
            keccak256(abi.encodePacked(_damageType)) != keccak256(abi.encodePacked("goodwill")),
            "Damage type is not covered."
        );

        damageType = _damageType;
        damage = _damage;
        liabilityStatus = true;
        currentState = State.disputed;

        emit liability_claim(_damageType, _damage);
        emit StateTransition(State.active, State.disputed);
    }
}
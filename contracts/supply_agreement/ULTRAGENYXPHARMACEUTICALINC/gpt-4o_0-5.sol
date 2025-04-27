// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { Draft, Active, Terminated, Disputed, Violated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public supplier;
    Party public buyer;

    uint256 public executionDate;
    uint256 public initialTerm = 3 * 365 days;
    uint256 public renewalTerm = 2 * 365 days;
    uint256 public terminationNoticePeriod = 90 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public isRenewed;
    uint256 public deliveryNoticePeriod = 5 days;
    uint256 public currentPrice;
    uint256 public nextPriceNegotiationDate;
    uint256 public priceIncreaseLimit = 10;
    bool public exclusiveSupply = true;
    bool public exclusivePurchase = true;
    string public governingLaw = "Federal Republic of Germany";
    uint256 public contractEndDate;
    string public deliveryPhase;
    uint256 public deliveryDate;
    bool public isRejected;
    bool public refundProcessed;
    bool public liabilityStatus;
    uint256 public violationDate;

    event SignAgreement();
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
    event StateTransition(State from, State to);

    modifier onlyInState(State _state) {
        require(currentState == _state, "Invalid state.");
        _;
    }

    modifier onlyParty() {
        require(msg.sender == supplier.wallet || msg.sender == buyer.wallet, "Unauthorized party.");
        _;
    }

    constructor(address payable _supplierWallet, address payable _buyerWallet) {
        supplier = Party("Cremer Oleo GmbH & Co KG", _supplierWallet, false);
        buyer = Party("Ultragenyx Pharmaceutical Inc.", _buyerWallet, false);
        currentState = State.Draft;
    }

    function signAgreement(uint256 _initialPrice, uint256 _deliveryNoticePeriod) public onlyInState(State.Draft) onlyParty {
        if (msg.sender == supplier.wallet) {
            supplier.signed = true;
        } else if (msg.sender == buyer.wallet) {
            buyer.signed = true;
        }

        if (supplier.signed && buyer.signed) {
            executionDate = block.timestamp;
            contractEndDate = executionDate + initialTerm;
            currentPrice = _initialPrice;
            deliveryNoticePeriod = _deliveryNoticePeriod;
            nextPriceNegotiationDate = executionDate + 365 days;
            currentState = State.Active;
            emit SignAgreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck() public onlyInState(State.Active) {
        require(block.timestamp > contractEndDate && !isTerminated, "Renewal conditions not met.");
        isRenewed = true;
        contractEndDate += renewalTerm;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public onlyInState(State.Active) onlyParty {
        require(block.timestamp <= contractEndDate - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public onlyInState(State.Active) {
        require(block.timestamp <= contractEndDate && terminationNoticeDate != 0, "Termination conditions not met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function adjustPricing(uint256 newPrice) public onlyInState(State.Active) onlyParty {
        require(block.timestamp > nextPriceNegotiationDate, "Price negotiation date not reached.");
        require((newPrice * 100) / currentPrice <= 100 + priceIncreaseLimit, "Price increase limit exceeded.");
        nextPriceNegotiationDate += 365 days;
        currentPrice = newPrice;
        emit AdjustPricing();
    }

    function initiateDelivery(string memory shipmentDetails) public onlyInState(State.Active) {
        require(msg.sender == supplier.wallet, "Only supplier can initiate delivery.");
        require(keccak256(bytes(deliveryPhase)) == keccak256(bytes("not_initiated")), "Delivery phase not valid.");
        deliveryPhase = "in_transit";
        emit InitiateDelivery();
    }

    function confirmDelivery(bool deliveryConfirmation) public onlyInState(State.Active) {
        require(msg.sender == buyer.wallet, "Only buyer can confirm delivery.");
        require(keccak256(bytes(deliveryPhase)) == keccak256(bytes("in_transit")) && deliveryConfirmation, "Delivery confirmation conditions not met.");
        deliveryPhase = "delivered";
        deliveryDate = block.timestamp;
        emit ConfirmDelivery();
    }

    function productQualityCheck(bool qualityTestResult) public onlyInState(State.Active) {
        require(msg.sender == buyer.wallet, "Only buyer can perform quality check.");
        require(keccak256(bytes(deliveryPhase)) == keccak256(bytes("delivered")) && block.timestamp <= deliveryDate + deliveryNoticePeriod, "Quality check conditions not met.");

        if (!qualityTestResult) {
            deliveryPhase = "rejected";
        } else {
            deliveryPhase = "accepted";
        }

        emit ProductQualityCheck();
    }

    function rejectProduct(string memory rejectionReason) public onlyInState(State.Active) {
        require(msg.sender == buyer.wallet, "Only buyer can reject product.");
        require(keccak256(bytes(deliveryPhase)) == keccak256(bytes("rejected")) && bytes(rejectionReason).length > 0, "Rejection conditions not met.");
        isRejected = true;
        emit RejectProduct();
    }

    function processRefund() public onlyInState(State.Active) {
        require(msg.sender == supplier.wallet, "Only supplier can process refund.");
        require(isRejected, "Refund conditions not met.");
        refundProcessed = true;
        deliveryPhase = "resolved";
        emit ProcessRefund();
    }

    function finalizeAcceptance() public onlyInState(State.Active) {
        require(msg.sender == buyer.wallet, "Only buyer can finalize acceptance.");
        require(keccak256(bytes(deliveryPhase)) == keccak256(bytes("accepted")), "Acceptance conditions not met.");
        deliveryPhase = "finalized";
        emit FinalizeAcceptance();
    }

    function breachExclusivity(bool breachDetected) public onlyInState(State.Active) onlyParty {
        require(breachDetected, "Breach not detected.");
        violationDate = block.timestamp;
        currentState = State.Violated;
        emit BreachExclusivity();
        emit StateTransition(State.Active, State.Violated);
    }

    function liabilityClaim(string memory damageType, uint256 damage) public onlyInState(State.Active) onlyParty {
        require(keccak256(bytes(damageType)) != keccak256(bytes("indirect loss")) && keccak256(bytes(damageType)) != keccak256(bytes("loss of profit")) && keccak256(bytes(damageType)) != keccak256(bytes("goodwill")), "Invalid damage type.");
        liabilityStatus = true;
        emit LiabilityClaim();
    }
}
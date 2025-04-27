pragma solidity ^0.8.0;

contract Agreement {
    // State definitions
    enum State { draft, active, terminated, disputed, violated, completed }

    // Contract variables
    address payable public partyAWallet;
    address payable public partyBWallet;
    string public supplierName;
    string public buyerName;
    bool public supplierSigned;
    bool public buyerSigned;
    uint public executionDate;
    uint public contractEndDate;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    bool public isTerminated;
    bool public isRenewed;
    uint public deliveryNoticePeriod;
    uint public currentPrice;
    uint public nextPriceNegotiationDate;
    uint public priceIncreaseLimit;
    bool public exclusiveSupply;
    bool public exclusivePurchase;
    string public governingLaw;

    // Additional variables
    uint public deliveryPhase;
    uint public shipmentDate;
    uint public deliveryDate;
    uint public rejectionDate;
    bool public isRejected;
    bool public refundProcessed;
    uint public violationDate;
    bool public liabilityStatus;
    uint public damage;

    // Event definitions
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
    event StateTransition(State prevState, State currentState);

    // Modifier to restrict access to specific parties
    modifier onlyParty(string memory partyName) {
        require(msg.sender == partyAWallet || msg.sender == partyBWallet, "Unauthorized party.");
        _;
    }

    // Constructor
    constructor() {
        currentState = State.draft;
    }

    // FSM transition functions
    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyAWallet || msg.sender == partyBWallet, "Unauthorized party.");
        if (msg.sender == partyAWallet) {
            supplierSigned = true;
        } else {
            buyerSigned = true;
        }
        if (supplierSigned && buyerSigned) {
            executionDate = block.timestamp;
            contractEndDate = executionDate + (3 * 365 days);
            currentPrice = 100; // Initialize with some default value
            deliveryNoticePeriod = 5 days;
            nextPriceNegotiationDate = executionDate + 365 days;
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > contractEndDate && !isTerminated, "Invalid state transition.");
        isRenewed = true;
        contractEndDate += (2 * 365 days);
        emit contract_renewal_check();
    }

    function notifyTermination() public onlyParty("Either Party") {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < contractEndDate - terminationNoticePeriod, "Invalid state transition.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < contractEndDate && terminationNoticeDate != 0, "Invalid state transition.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function adjustPricing(uint newPrice) public onlyParty("Either Party") {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > nextPriceNegotiationDate, "Invalid state transition.");
        require((newPrice - currentPrice) / currentPrice <= priceIncreaseLimit, "Invalid price increase.");
        nextPriceNegotiationDate += 365 days;
        currentPrice = newPrice;
        emit adjust_pricing();
    }

    function initiateDelivery(string memory shipmentDetails) public onlyParty("partyA.name") {
        require(currentState == State.active, "Invalid state transition.");
        require(deliveryPhase == 0, "Invalid delivery phase.");
        deliveryPhase = 1;
        shipmentDate = block.timestamp;
        emit initiate_delivery();
    }

    function confirmDelivery(bool deliveryConfirmation) public onlyParty("partyB.name") {
        require(currentState == State.active, "Invalid state transition.");
        require(deliveryPhase == 1 && deliveryConfirmation, "Invalid delivery confirmation.");
        deliveryPhase = 2;
        deliveryDate = block.timestamp;
        emit confirm_delivery();
    }

    function productQualityCheck(bool qualityTestResult) public onlyParty("partyB.name") {
        require(currentState == State.active, "Invalid state transition.");
        require(deliveryPhase == 2 && block.timestamp - deliveryDate <= deliveryNoticePeriod, "Invalid quality check.");
        if (!qualityTestResult) {
            deliveryPhase = 3;
        } else {
            deliveryPhase = 4;
        }
        emit product_quality_check();
    }

    function rejectProduct(string memory rejectionReason) public onlyParty("partyB.name") {
        require(currentState == State.active, "Invalid state transition.");
        require(deliveryPhase == 3 && bytes(rejectionReason).length > 0, "Invalid rejection reason.");
        rejectionDate = block.timestamp;
        isRejected = true;
        emit reject_product();
    }

    function processRefund() public onlyParty("partyA.name") {
        require(currentState == State.active, "Invalid state transition.");
        require(isRejected, "Invalid refund process.");
        refundProcessed = true;
        deliveryPhase = 5;
        emit process_refund();
    }

    function finalizeAcceptance() public onlyParty("partyB.name") {
        require(currentState == State.active, "Invalid state transition.");
        require(deliveryPhase == 4, "Invalid acceptance.");
        deliveryPhase = 6;
        emit finalize_acceptance();
    }

    function breachExclusivity(bool breachDetected) public onlyParty("Either Party") {
        require(currentState == State.active, "Invalid state transition.");
        require(breachDetected, "Invalid breach detection.");
        violationDate = block.timestamp;
        currentState = State.violated;
        emit breach_exclusivity();
        emit StateTransition(State.active, State.violated);
    }

    function liabilityClaim(string memory damageType, uint damageAmount) public onlyParty("Either Party") {
        require(currentState == State.active, "Invalid state transition.");
        require(bytes(damageType).length > 0 && damageAmount > 0, "Invalid liability claim.");
        liabilityStatus = true;
        damage = damageAmount;
        currentState = State.disputed;
        emit liability_claim();
        emit StateTransition(State.active, State.disputed);
    }
}

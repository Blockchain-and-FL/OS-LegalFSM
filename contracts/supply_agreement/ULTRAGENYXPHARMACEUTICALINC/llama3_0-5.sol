pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, disputed, violated, completed }

    address public partyA;
    address public partyB;
    string public supplierName;
    string public buyerName;
    bool public supplierSigned;
    bool public buyerSigned;
    uint public executionDate;
    uint public contractEndDate;
    uint public renewalTerm;
    uint public terminationNoticePeriod;
    uint public deliveryNoticePeriod;
    uint public currentPrice;
    uint public nextPriceNegotiationDate;
    uint public priceIncreaseLimit;
    bool public exclusiveSupply;
    bool public exclusivePurchase;
    string public governingLaw;
    bool public isTerminated;
    bool public isRenewed;
    uint public terminationNoticeDate;
    uint public terminationDate;
    string public deliveryPhase;
    uint public deliveryDate;
    bool public isRejected;
    uint public rejectionDate;
    bool public refundProcessed;
    uint public violationDate;
    bool public liabilityStatus;
    uint public damage;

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
    event StateTransition(State, State);

    constructor() {
        supplierName = "Cremer Oleo GmbH & Co KG";
        buyerName = "Ultragenyx Pharmaceutical Inc.";
        supplierSigned = false;
        buyerSigned = false;
        executionDate = 1353369600; // 2012-11-19
        renewalTerm = 2 * 365 days;
        terminationNoticePeriod = 90 days;
        deliveryNoticePeriod = 5 days;
        priceIncreaseLimit = 10;
        exclusiveSupply = true;
        exclusivePurchase = true;
        governingLaw = "Federal Republic of Germany";
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            supplierSigned = true;
        } else {
            buyerSigned = true;
        }
        if (supplierSigned && buyerSigned) {
            executionDate = block.timestamp;
            contractEndDate = executionDate + 3 * 365 days;
            currentPrice = 100; // initialize with first negotiated price
            deliveryNoticePeriod = 5 days;
            nextPriceNegotiationDate = executionDate + 365 days;
            currentState = State.active;
        }
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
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
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function adjustPricing(uint newPrice) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > nextPriceNegotiationDate, "Invalid state transition.");
        require((newPrice - currentPrice) / currentPrice * 100 <= priceIncreaseLimit, "Invalid price increase.");
        nextPriceNegotiationDate = block.timestamp + 365 days;
        currentPrice = newPrice;
        emit adjust_pricing();
    }

    function initiateDelivery(string memory shipmentDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(deliveryPhase == "not_initiated", "Invalid state transition.");
        deliveryPhase = "in_transit";
        emit initiate_delivery();
    }

    function confirmDelivery(bool deliveryConfirmation) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(deliveryPhase == "in_transit" && deliveryConfirmation, "Invalid state transition.");
        deliveryPhase = "delivered";
        deliveryDate = block.timestamp;
        emit confirm_delivery();
    }

    function productQualityCheck(bool qualityTestResult) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(deliveryPhase == "delivered" && block.timestamp < deliveryDate + deliveryNoticePeriod, "Invalid state transition.");
        if (!qualityTestResult) {
            deliveryPhase = "rejected";
        } else {
            deliveryPhase = "accepted";
        }
        emit product_quality_check();
    }

    function rejectProduct(string memory rejectionReason) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(deliveryPhase == "rejected" && bytes(rejectionReason).length > 0, "Invalid state transition.");
        rejectionDate = block.timestamp;
        isRejected = true;
        emit reject_product();
    }

    function processRefund() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(isRejected, "Invalid state transition.");
        refundProcessed = true;
        deliveryPhase = "resolved";
        emit process_refund();
    }

    function finalizeAcceptance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(deliveryPhase == "accepted", "Invalid state transition.");
        deliveryPhase = "finalized";
        emit finalize_acceptance();
    }

    function breachExclusivity(bool breachDetected) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(breachDetected, "Invalid state transition.");
        violationDate = block.timestamp;
        currentState = State.violated;
        emit breach_exclusivity();
        emit StateTransition(State.active, State.violated);
    }

    function liabilityClaim(string memory damageType, uint damageAmount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(keccak256(abi.encodePacked(damageType)) != keccak256(abi.encodePacked("indirect loss")) && keccak256(abi.encodePacked(damageType)) != keccak256(abi.encodePacked("loss of profit")) && keccak256(abi.encodePacked(damageType)) != keccak256(abi.encodePacked("goodwill")), "Invalid damage type.");
        liabilityStatus = true;
        damage = damageAmount;
        currentState = State.disputed;
        emit liability_claim();
        emit StateTransition(State.active, State.disputed);
    }
}

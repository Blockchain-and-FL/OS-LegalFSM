// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    struct Party {
        string name;
        bool signedContract;
    }

    Party public supplier = Party("Cremer Oleo GmbH & Co KG", false);
    Party public buyer = Party("Ultragenyx Pharmaceutical Inc.", false);

    enum State { Draft, Active, Terminated, Disputed, Violated }
    State public currentState;

    uint public executionDate;
    uint constant initialTerm = 3 * 365 days;
    uint constant renewalTerm = 2 * 365 days;
    uint constant terminationNoticePeriod = 90 days;
    uint public contractEndDate;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    bool public isRenewed;
    uint constant deliveryNoticePeriod = 5 days;
    uint public currentPrice;
    uint public nextPriceNegotiationDate;
    uint constant priceIncreaseLimit = 10; // in percentages
    bool public exclusiveSupply = true;
    bool public exclusivePurchase = true;
    string public governingLaw = "Federal Republic of Germany";

    // Delivery details
    enum DeliveryPhase { NotInitiated, InTransit, Delivered, Accepted, Rejected, Resolved, Finalized }
    DeliveryPhase public deliveryPhase = DeliveryPhase.NotInitiated;
    uint public deliveryDate;
    uint public rejectionDate;
    bool public isRejected;
    bool public refundProcessed;

    event AgreementSigned(string partyName);
    event ContractRenewed();
    event TerminationNotified();
    event AgreementTerminated();
    event PricingAdjusted(uint newPrice);
    event DeliveryInitiated(string shipmentDetails);
    event DeliveryConfirmed(uint deliveryDate);
    event ProductQualityChecked(bool qualityTestResult);
    event ProductRejected(string rejectionReason);
    event RefundProcessed();
    event AcceptanceFinalized();
    event ExclusivityBreached(string breachDetails, uint violationDate);
    event LiabilityClaimed(string damageType, uint damage);

    modifier onlyInState(State state) {
        require(currentState == state, "Invalid state transition.");
        _;
    }

    modifier onlyBefore(uint time) {
        require(block.timestamp < time, "Action not allowed after specified time.");
        _;
    }

    modifier onlyAfter(uint time) {
        require(block.timestamp > time, "Action not allowed before specified time.");
        _;
    }

    modifier guardBeforeContractEndDate() {
        require(block.timestamp < contractEndDate, "Contract already expired.");
        _;
    }

    function signAgreement(string memory actorName, uint initialPrice, uint deliveryNotice) public onlyInState(State.Draft) {
        require(keccak256(bytes(actorName)) == keccak256(bytes(supplier.name)) || keccak256(bytes(actorName)) == keccak256(bytes(buyer.name)), "Actor not recognized.");
        
        if (keccak256(bytes(actorName)) == keccak256(bytes(supplier.name))) {
            supplier.signedContract = true;
        } else if (keccak256(bytes(actorName)) == keccak256(bytes(buyer.name))) {
            buyer.signedContract = true;
        }

        emit AgreementSigned(actorName);

        if (supplier.signedContract && buyer.signedContract) {
            executionDate = block.timestamp;
            contractEndDate = executionDate + initialTerm;
            currentPrice = initialPrice;
            nextPriceNegotiationDate = executionDate + 365 days;
            currentState = State.Active;
        }
    }

    function contractRenewalCheck() public onlyInState(State.Active) onlyAfter(contractEndDate) {
        require(!isTerminated, "Cannot renew terminated contract.");
        isRenewed = true;
        contractEndDate = contractEndDate + renewalTerm;
        emit ContractRenewed();
    }

    function notifyTermination(string memory actorName) public onlyInState(State.Active) onlyBefore(contractEndDate - terminationNoticePeriod) {
        terminationNoticeDate = block.timestamp;
        emit TerminationNotified();
    }

    function terminateAgreement() public onlyInState(State.Active) guardBeforeContractEndDate onlyAfter(terminationNoticeDate) {
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit AgreementTerminated();
    }

    function adjustPricing(uint newPrice, string memory actorName) public onlyInState(State.Active) onlyAfter(nextPriceNegotiationDate) {
        require(keccak256(bytes(actorName)) == keccak256(bytes(supplier.name)) || keccak256(bytes(actorName)) == keccak256(bytes(buyer.name)), "Actor not recognized.");
        require(newPrice <= (currentPrice + (currentPrice * priceIncreaseLimit / 100)), "Price increase exceeds the limit.");
        currentPrice = newPrice;
        nextPriceNegotiationDate += 365 days;
        emit PricingAdjusted(newPrice);
    }

    function initiateDelivery(string memory shipmentDetails) public onlyInState(State.Active) onlyAfter(nextPriceNegotiationDate) {
        require(deliveryPhase == DeliveryPhase.NotInitiated, "Delivery already started.");
        deliveryPhase = DeliveryPhase.InTransit;
        emit DeliveryInitiated(shipmentDetails);
    }

    function confirmDelivery(bool deliveryConfirmation, uint _deliveryDate, string memory actorName) public onlyInState(State.Active) {
        require(deliveryPhase == DeliveryPhase.InTransit, "Cannot confirm non-in-transit delivery.");
        require(keccak256(bytes(actorName)) == keccak256(bytes(buyer.name)), "Actor not recognized.");
        require(deliveryConfirmation, "Delivery not confirmed.");

        deliveryDate = _deliveryDate;
        deliveryPhase = DeliveryPhase.Delivered;
        emit DeliveryConfirmed(deliveryDate);
    }

    function productQualityCheck(bool qualityTestResult, uint _deliveryDate, string memory actorName) public onlyInState(State.Active) {
        require(deliveryPhase == DeliveryPhase.Delivered, "Delivery not confirmed yet.");
        require(block.timestamp <= (_deliveryDate + deliveryNoticePeriod), "Quality check period expired.");

        if (!qualityTestResult) {
            deliveryPhase = DeliveryPhase.Rejected;
        } else {
            deliveryPhase = DeliveryPhase.Accepted;
        }
        
        emit ProductQualityChecked(qualityTestResult);
    }

    function rejectProduct(string memory rejectionReason, string memory actorName) public onlyInState(State.Active) {
        require(deliveryPhase == DeliveryPhase.Rejected, "Product has not been rejected.");
        require(keccak256(bytes(actorName)) == keccak256(bytes(buyer.name)), "Actor not recognized.");

        isRejected = true;
        rejectionDate = block.timestamp;
        emit ProductRejected(rejectionReason);
        // Here you would implement the notification logic to notify party A
    }

    function processRefund(string memory actorName) public onlyInState(State.Active) {
        require(deliveryPhase == DeliveryPhase.Rejected, "Product not rejected.");
        require(!refundProcessed, "Refund already processed.");

        refundProcessed = true;
        deliveryPhase = DeliveryPhase.Resolved;
        emit RefundProcessed();
    }

    function finalizeAcceptance(string memory actorName) public onlyInState(State.Active) {
        require(deliveryPhase == DeliveryPhase.Accepted, "Product not accepted.");
        require(keccak256(bytes(actorName)) == keccak256(bytes(buyer.name)), "Actor not recognized.");

        deliveryPhase = DeliveryPhase.Finalized;
        emit AcceptanceFinalized();
    }

    function breachExclusivity(bool breachDetected, string memory actorName, string memory breachDetails) public onlyInState(State.Active) {
        require(breachDetected, "No breach detected.");
        require(keccak256(bytes(actorName)) == keccak256(bytes(supplier.name)) || keccak256(bytes(actorName)) == keccak256(bytes(buyer.name)), "Actor not recognized.");

        currentState = State.Violated;
        uint violationDate = block.timestamp;
        emit ExclusivityBreached(breachDetails, violationDate);
    }

    function liabilityClaim(string memory damageType, uint damage, string memory actorName) public onlyInState(State.Active) {
        require(keccak256(bytes(damageType)) != keccak256(bytes("indirect loss")), "Indirect losses are not claimable.");
        require(keccak256(bytes(actorName)) == keccak256(bytes(supplier.name)) || keccak256(bytes(actorName)) == keccak256(bytes(buyer.name)), "Actor not recognized.");

        currentState = State.Disputed;
        emit LiabilityClaimed(damageType, damage);
    }
}

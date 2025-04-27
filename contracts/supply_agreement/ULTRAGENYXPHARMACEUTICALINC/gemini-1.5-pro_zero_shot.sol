pragma solidity ^0.8.0;

contract SupplyAgreement {

    string public supplierName;
    string public buyerName;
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
    string public deliveryPhase; // "not_initiated", "in_transit", "delivered", "rejected", "accepted", "resolved", "finalized"
     uint256 public deliveryDate;
    bool public isRejected;
    bool public refundProcessed;
    uint256 public violationDate;
    bool public liabilityStatus;
    uint256 public damage;
    

    enum State { Draft, Active, Terminated, Disputed, Violated }
    State public currentState;


    constructor() {
        supplierName = "Cremer Oleo GmbH & Co KG";
        buyerName = "Ultragenyx Pharmaceutical Inc.";
        initialTerm = 3 * 365 days;
        renewalTerm = 2 * 365 days;
        terminationNoticePeriod = 90 days;
        priceIncreaseLimit = 10 * 10**16; // 10% represented as a fixed-point number
        exclusiveSupply = true;
        exclusivePurchase = true;
        governingLaw = "Federal Republic of Germany";
        currentState = State.Draft;
        deliveryPhase = "not_initiated";

    }


    function signAgreement() external {
        require(currentState == State.Draft, "Contract is not in Draft state");

        if (msg.sender == supplierName) { // String comparison is a simplification, would require additional logic in a real-world scenario
                supplierSigned = true;
             } else if (msg.sender == buyerName){
                buyerSigned = true;
             }
        

        if (supplierSigned && buyerSigned) {
            executionDate = block.timestamp;
            contractEndDate = executionDate + initialTerm;

            // In a real contract, initial price and deliveryNoticePeriod would be passed as arguments. 
            // Here, we initialize them with placeholder values for demonstration purposes.
            currentPrice = 1000 * 10**18; // Example: 1000 units of currency
            
            nextPriceNegotiationDate = executionDate + 365 days;
            currentState = State.Active;    

        }
    }


       function contractRenewalCheck() external {
        require(currentState == State.Active, "Contract is not in Active state");
        require(block.timestamp >= contractEndDate && !isTerminated, "Renewal conditions not met");

        isRenewed = true;
        contractEndDate = contractEndDate + renewalTerm;
       }


    function notifyTermination() external {
        require(currentState == State.Active, "Contract is not in Active state");
        require(block.timestamp < contractEndDate - terminationNoticePeriod, "Termination notice period has passed");

        terminationNoticeDate = block.timestamp;
    }


    function terminateAgreement() external {
        require(currentState == State.Active, "Contract is not in Active state");
        require(block.timestamp < contractEndDate, "Termination date has passed");
        require(terminationNoticeDate != 0, "Termination not initiated");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
    }



        function adjustPricing(uint256 newPrice) external {
           require(currentState == State.Active, "Contract is not in Active state");
           require(block.timestamp >= nextPriceNegotiationDate, "Not time for price negotiation yet");
           // Requires prior price to work; Placeholder
           require((newPrice * 10**18) / currentPrice <= (100 + priceIncreaseLimit) * 10**16 / 10**18 , "Price increase exceeds limit"); // Example: 10% limit

        currentPrice = newPrice;
        nextPriceNegotiationDate = nextPriceNegotiationDate + 365 days; 
    }




    // Delivery related functions (simplified for demonstration)
     function initiateDelivery(string memory shipmentDetails) external {
         require(currentState == State.Active, "Contract is not active");
          require(keccak256(abi.encodePacked(deliveryPhase)) == keccak256(abi.encodePacked("not_initiated")));


        deliveryPhase = "in_transit";
       // record shipmentDetails (in a real scenario, store this data)
    }

    function confirmDelivery(bool deliveryConfirmation) external {
         require(currentState == State.Active, "Contract is not active");
        require(keccak256(abi.encodePacked(deliveryPhase)) == keccak256(abi.encodePacked("in_transit")));
        require (deliveryConfirmation == true);


        deliveryPhase = "delivered";
        deliveryDate = block.timestamp;

    }

    function productQualityCheck(bool qualityTestResult) external {
         require(currentState == State.Active, "Contract is not active");
        require(keccak256(abi.encodePacked(deliveryPhase)) == keccak256(abi.encodePacked("delivered")));
        require(block.timestamp <= deliveryDate + deliveryNoticePeriod, "Quality check period expired");

        if (!qualityTestResult) {
            deliveryPhase = "rejected";
        } else {
            deliveryPhase = "accepted";
        }
    }


    function rejectProduct(string memory rejectionReason) external {
                  require(currentState == State.Active, "Contract is not active");
         require(keccak256(abi.encodePacked(deliveryPhase)) == keccak256(abi.encodePacked("rejected")), "Delivery not rejected");
        // Placeholder for validating rejectionReason. In a real contract, perform appropriate validation.


       // Placeholder implementation. In reality, you'd emit an event or use a different mechanism for notification
       isRejected = true;
    }



     function processRefund() external  {
                  require(currentState == State.Active, "Contract is not active");
          require(isRejected, "Product not rejected");


        refundProcessed = true;
        deliveryPhase = "resolved";


    }



    function finalizeAcceptance() external  {
         require(currentState == State.Active, "Contract is not active");
          require(keccak256(abi.encodePacked(deliveryPhase)) == keccak256(abi.encodePacked("accepted")));


        deliveryPhase = "finalized";


    }






    function breachExclusivity() external  {
         require(currentState == State.Active, "Contract is not active");

        // Record breach details (in a real scenario, store this data and/or emit an event)
        violationDate = block.timestamp;
        currentState = State.Violated;
    }

    function liabilityClaim(string memory damageType, uint256 damageAmount) external {
           require(currentState == State.Active, "Contract is not active");
        // Placeholder for validating damageType.  Perform appropriate validation based on contract terms.

        liabilityStatus = true;
        damage = damageAmount;
        currentState = State.Disputed;
    }

}
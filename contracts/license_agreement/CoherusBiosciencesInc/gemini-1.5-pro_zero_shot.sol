pragma solidity ^0.8.0;

contract Agreement {

    struct Party {
        string name;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    uint256 public executionDate;
    uint256 public signDate;
    uint256 public endDate;
    uint256 public effectivePeriod;
    bool public isTerminated;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public marketShareRequirement;
    bool public marketShareAchieved;
    bool public competitiveProductSold;
    bool public controlChange;
    bool public isCompetitor;
    string public IPRights;
    bool public transferStatus;
    bool public auditStatus;
    uint256 public royaltyRatePreSale;
    uint256 public royaltyRatePostSale;
    uint256 public firstSaleDate;
    bool public minimumResourceCommitment;
    bool public jointInventions;
    bool public trademarkLicenseGranted;
    string public biologicsLicense;
    uint256 public costPrice;
    uint256 public remedyDate;
    string public inventoryStatus;
    uint256 public violationDate;
    string public violationDetails;


    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    constructor() {
        partyA.name = "Bioeq IP AG";
        partyB.name = "Coherus BioSciences, Inc.";
        executionDate = block.timestamp; // Placeholder, replace with actual date
        effectivePeriod = 5 * 365 days;
        terminationNoticePeriod = 18 * 30 days; // Approximation
        marketShareRequirement = 20;
        IPRights = partyA.name;
        royaltyRatePreSale = 10;
        royaltyRatePostSale = 15;
        minimumResourceCommitment = true;
        biologicsLicense = partyB.name;
        costPrice = 500;
        currentState = State.Draft;
    }


    event AgreementSigned(uint256 signDate);
    event FirstSaleRecorded(uint256 firstSaleDate);
    event MarketShareChecked(bool marketShareAchieved);
    event RemedyDateRecorded(uint256 remedyDate);
    event AgreementTerminated(uint256 terminationDate);
    event RoyaltyPaid(uint256 amount);
    event AuditConducted();
    event JointInventionCreated();
    event TrademarkLicenseGranted();
    event TerminationNotified(uint256 terminationNoticeDate);
    event BiologicsLicenseTransferred();
    event InventoryHandled(string inventoryStatus);
    event ViolationRecorded(uint256 violationDate, string violationDetails);




    modifier onlyParty(string memory _partyName) {
        require(
            keccak256(bytes(msg.sender)) == keccak256(bytes(partyA.name)) || keccak256(bytes(msg.sender)) == keccak256(bytes(partyB.name)),
            "Only parties to the agreement can call this function."
        ) ; // Using an address in place of a string // Placeholder msg.sender, needs a way to identify parties.
        _;
    }



    function signAgreement() public onlyParty(msg.sender)  { // Placeholder msg.sender
        require(currentState == State.Draft, "Agreement is not in draft state.");

        if (msg.sender == partyA.name) {  // Placeholder msg.sender
            partyA.signed = true;
        } else if (msg.sender == partyB.name) { // Placeholder msg.sender
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            signDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit AgreementSigned(signDate);
        }
    }


    function recordFirstSale() public onlyParty(partyB.name) {
      require(currentState == State.Active, "Agreement is not active.");
      require(block.timestamp <= endDate, "Effective period has ended.");
      require(firstSaleDate == 0, "First sale date already recorded.");

      firstSaleDate = block.timestamp;
      emit FirstSaleRecorded(firstSaleDate);  
    }

    function checkMarketShare(uint256 _marketShare) public onlyParty(partyA.name) {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp > firstSaleDate, "First sale has not occurred yet.");

        if (_marketShare < marketShareRequirement && remedyDate != 0) {
            remedyDate = block.timestamp;
            emit RemedyDateRecorded(remedyDate);
        } else {
            marketShareAchieved = true;
            emit MarketShareChecked(marketShareAchieved);
        }
    }


 function checkRemedyPeriod(uint256 _marketShare) public onlyParty(partyA.name) {
        require(currentState == State.Active, "Agreement is not active.");
        require(remedyDate != 0, "Remedy date not set.");
        require(block.timestamp > remedyDate + 3 * 30 days, "Remedy period not over.");  // Approximation of 3 months
        require(_marketShare < marketShareRequirement, "Market share requirement met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit AgreementTerminated(terminationDate);
    }


    function sellCompetitiveProduct(bool _competitiveProductSold) public onlyParty(partyB.name) {
        require(currentState == State.Active, "Agreement is not active.");
        require(_competitiveProductSold == true, "Competitive product not sold.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit AgreementTerminated(terminationDate);

    }


    function changeControl(bool _controlChanged, bool _isCompetitor) public onlyParty(partyB.name) {
        require(currentState == State.Active, "Agreement is not active.");
        require(_controlChanged && _isCompetitor, "Control change conditions not met.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit AgreementTerminated(terminationDate);
    }


 function payRoyalty(uint256 _saleAmount) public onlyParty(partyB.name) {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp > executionDate, "Agreement not yet executed.");

        uint256 royalty;

        if (firstSaleDate == 0) {
            firstSaleDate = block.timestamp;
            royalty = (_saleAmount * royaltyRatePreSale) / 100;
            emit FirstSaleRecorded(firstSaleDate);
        } else {
            royalty = (_saleAmount * royaltyRatePostSale) / 100;
        }

        // Placeholder for royalty transfer, replace with actual transfer mechanism
        emit RoyaltyPaid(royalty);
    }


    function conductAudit() public onlyParty(partyA.name) {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp > executionDate && block.timestamp <= endDate, "Not within audit period.");
        auditStatus = true;
        emit AuditConducted();

    }



    function createJointInvention() public onlyParty(msg.sender) { // Placeholder msg.sender
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp > executionDate && block.timestamp <= endDate, "Not within the agreement period.");

        jointInventions = true;
        // Placeholder for license granting
        emit JointInventionCreated();

    }


    function grantTrademarkLicense() public onlyParty(partyB.name) {
        require(currentState == State.Terminated, "Agreement not terminated.");
        require(!trademarkLicenseGranted, "Trademark license already granted.");


        trademarkLicenseGranted = true;
          emit TrademarkLicenseGranted();
    }

 function notifyTermination() public onlyParty(msg.sender) { // Placeholder msg.sender
     require(currentState == State.Active, "Agreement not active.");
     require(block.timestamp < endDate - terminationNoticePeriod && block.timestamp > firstSaleDate + 12 * 30 days, "Outside notification window." );

        terminationNoticeDate = block.timestamp;  
        emit TerminationNotified(terminationNoticeDate);
    }


 function terminateAgreement() public {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Conditions for termination not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit AgreementTerminated(terminationDate);
    }


    function transferBiologicsLicense() public onlyParty(partyB.name) {
      require(currentState == State.Terminated, "Agreement is not terminated.");
      require(block.timestamp <= terminationDate + 30 days, "Transfer window expired.");
        biologicsLicense = partyA.name;
         emit BiologicsLicenseTransferred();

    }


function handleInventory(string memory _inventoryDecision, uint256 _inventoryQuantity) public onlyParty(partyB.name) {
  require(currentState == State.Terminated, "Agreement is not terminated.");
  require(block.timestamp <= terminationDate + 45 days, "Inventory handling window expired.");

    if (keccak256(bytes(_inventoryDecision)) == keccak256(bytes("sell"))) {
        // Placeholder for allowing continued sales
        inventoryStatus = "expired"; // Set after 45 days
    } else if (keccak256(bytes(_inventoryDecision)) == keccak256(bytes("transfer"))) {
        // Placeholder for transferring funds.  Needs a transfer mechanism
        inventoryStatus = "transferred";
    }    

        emit InventoryHandled(inventoryStatus);

}

    function poachEmployee(bool _isHiredEmployee) public onlyParty(msg.sender) { // Placeholder msg.sender
       require(currentState == State.Active, "Agreement not active.");
        require(block.timestamp <= executionDate + 8 * 365 days && _isHiredEmployee, "No-poach violation conditions not met.");
         violationDate = block.timestamp;
         violationDetails = "Violation of no-poach clause";

        currentState = State.Violated;
          emit ViolationRecorded(violationDate, violationDetails);
    }


}
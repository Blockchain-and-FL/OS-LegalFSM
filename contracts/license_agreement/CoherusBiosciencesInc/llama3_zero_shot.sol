pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    uint private executionDate;
    uint private signDate;
    uint private endDate;
    bool private isTerminated;
    uint private terminationNoticePeriod;
    uint private terminationNoticeDate;
    uint private terminationDate;
    uint private marketShareRequirement;
    bool private marketShareAchieved;
    bool private competitiveProductSold;
    bool private controlChange;
    bool private isCompetitor;
    address private IPRights;
    bool private transferStatus;
    bool private auditStatus;
    uint private royaltyRatePreSale;
    uint private royaltyRatePostSale;
    uint private firstSaleDate;
    bool private minimumResourceCommitment;
    bool private jointInventions;
    bool private trademarkLicenseGranted;
    address private biologicsLicense;
    uint private costPrice;
    uint private remedyDate;
    uint private violationDate;
    string private violationDetails;
    bool private inventoryStatus;

    // Events
    event SignAgreement(address indexed party);
    event RecordFirstSale(uint indexed saleDate);
    event CheckMarketShare(uint indexed marketShare);
    event CheckRemedyPeriod(uint indexed remedyDate);
    event SellCompetitiveProduct(bool indexed competitiveProductSold);
    event ChangeControl(bool indexed controlChanged, bool indexed isCompetitor);
    event PayRoyalty(uint indexed saleAmount);
    event ConductAudit();
    event CreateJointInvention();
    event GrantTrademarkLicense();
    event NotifyTermination(uint indexed terminationNoticeDate);
    event TerminateAgreement();
    event TransferBiologicsLicense();
    event HandleInventory(string indexed inventoryDecision, uint indexed inventoryQuantity);
    event PoachEmployee(bool indexed isHiredEmployee);

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only party A can perform this action");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only party B can perform this action");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only either party can perform this action");
        _;
    }

    // Constructor
    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        executionDate = 1572643200; // 2019-11-02
        effectivePeriod = 5 * 365 days;
        terminationNoticePeriod = 18 months;
        marketShareRequirement = 20;
        royaltyRatePreSale = 10;
        royaltyRatePostSale = 15;
        costPrice = 500;
    }

    // State transitions
    function signAgreement() public {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            signDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            emit SignAgreement(msg.sender);
        }
    }

    function recordFirstSale() public onlyPartyB {
        require(block.timestamp > executionDate, "First sale can only be recorded after execution date");
        firstSaleDate = block.timestamp;
        emit RecordFirstSale(firstSaleDate);
    }

    function checkMarketShare(uint _marketShare) public onlyPartyA {
        require(block.timestamp > firstSaleDate, "Market share can only be checked after first sale");
        if (_marketShare < marketShareRequirement && remedyDate != 0) {
            remedyDate = block.timestamp;
        } else {
            marketShareAchieved = true;
        }
        emit CheckMarketShare(_marketShare);
    }

    function checkRemedyPeriod(uint _marketShare) public onlyPartyA {
        require(block.timestamp > remedyDate + 3 months, "Remedy period can only be checked after 3 months of remedy date");
        require(_marketShare < marketShareRequirement, "Market share must be below requirement");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit CheckRemedyPeriod(remedyDate);
    }

    function sellCompetitiveProduct(bool _competitiveProductSold) public onlyPartyB {
        require(_competitiveProductSold, "Competitive product must be sold");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit SellCompetitiveProduct(_competitiveProductSold);
    }

    function changeControl(bool _controlChanged, bool _isCompetitor) public onlyPartyB {
        require(_controlChanged && _isCompetitor, "Control must be changed and competitor must be true");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit ChangeControl(_controlChanged, _isCompetitor);
    }

    function payRoyalty(uint _saleAmount) public onlyPartyB {
        require(block.timestamp > executionDate, "Royalty can only be paid after execution date");
        if (firstSaleDate == 0) {
            firstSaleDate = block.timestamp;
            uint royalty = _saleAmount * royaltyRatePreSale / 100;
            payable(partyA).transfer(royalty);
        } else {
            uint royalty = _saleAmount * royaltyRatePostSale / 100;
            payable(partyA).transfer(royalty);
        }
        emit PayRoyalty(_saleAmount);
    }

    function conductAudit() public onlyPartyA {
        require(block.timestamp > executionDate, "Audit can only be conducted after execution date");
        require(block.timestamp < endDate, "Audit can only be conducted within effective period");
        auditStatus = true;
        emit ConductAudit();
    }

    function createJointInvention() public onlyEitherParty {
        require(block.timestamp > executionDate, "Joint invention can only be created after execution date");
        require(block.timestamp < endDate, "Joint invention can only be created within effective period");
        jointInventions = true;
        emit CreateJointInvention();
    }

    function grantTrademarkLicense() public onlyPartyB {
        require(isTerminated, "Trademark license can only be granted after termination");
        require(!trademarkLicenseGranted, "Trademark license has already been granted");
        trademarkLicenseGranted = true;
        emit GrantTrademarkLicense();
    }

    function notifyTermination() public onlyEitherParty {
        require(block.timestamp < endDate - terminationNoticePeriod, "Termination notice can only be sent before termination notice period");
        require(block.timestamp > firstSaleDate + 12 months, "Termination notice can only be sent after 12 months of first sale");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination(terminationNoticeDate);
    }

    function terminateAgreement() public {
        require(block.timestamp < endDate, "Agreement can only be terminated before end date");
        require(terminationNoticeDate != 0, "Termination notice must be sent before termination");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit TerminateAgreement();
    }

    function transferBiologicsLicense() public onlyPartyB {
        require(isTerminated, "Biologics license can only be transferred after termination");
        require(block.timestamp < terminationDate + 30 days, "Biologics license can only be transferred within 30 days of termination");
        biologicsLicense = partyA;
        emit TransferBiologicsLicense();
    }

    function handleInventory(string memory _inventoryDecision, uint _inventoryQuantity) public onlyPartyB {
        require(isTerminated, "Inventory can only be handled after termination");
        if (keccak256(abi.encodePacked(_inventoryDecision)) == keccak256(abi.encodePacked("sell"))) {
            // Allow party B to continue sales for 45 days
            inventoryStatus = "sell";
        } else if (keccak256(abi.encodePacked(_inventoryDecision)) == keccak256(abi.encodePacked("transfer"))) {
            // Transfer inventory to party A
            payable(partyA).transfer(_inventoryQuantity * costPrice);
            inventoryStatus = "transferred";
        }
        emit HandleInventory(_inventoryDecision, _inventoryQuantity);
    }

    function poachEmployee(bool _isHiredEmployee) public onlyEitherParty {
        require(block.timestamp < executionDate + 8 years, "Poach employee can only be performed within 8 years of execution date");
        require(_isHiredEmployee, "Employee must be hired");
        violationDate = block.timestamp;
        violationDetails = "Violation of no-poach clause";
        emit PoachEmployee(_isHiredEmployee);
    }
}

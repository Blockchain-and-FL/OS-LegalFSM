// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    struct Party {
        string name;
        bool signed;
    }

    Party public partyA = Party("Bioeq IP AG", false);
    Party public partyB = Party("Coherus BioSciences, Inc.", false);

    uint256 public executionDate = 1572652800; // "2019-11-02"
    uint256 public signDate;
    uint256 public endDate;
    uint256 public effectivePeriod = 5 * 365 days;
    bool public isTerminated = false;
    uint256 public terminationNoticePeriod = 18 * 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;

    uint256 marketShareRequirement = 20;
    bool public marketShareAchieved = false;
    bool public competitiveProductSold = false;
    bool public controlChange = false;
    bool public isCompetitor = false;
    address public IPRights = address(partyA.name);
    bool public transferStatus = false;
    bool public auditStatus = false;
    uint256 royaltyRatePreSale = 10;
    uint256 royaltyRatePostSale = 15;
    uint256 public firstSaleDate;
    bool public minimumResourceCommitment = true;
    bool public jointInventions = false;
    bool public trademarkLicenseGranted = false;
    address public biologicsLicense = address(partyB.name);
    uint256 costPrice = 500;
    uint256 public remedyDate;
    string private _state = "draft";
    bool public violationDetails;
    uint256 public terminationDecisionDeadline;
    string public inventoryStatus;
    uint256 public violationDate;
    
    modifier onlyEitherParty() {
        require(msg.sender == address(partyA.name) || msg.sender == address(partyB.name), "Only party A or B can perform this action");
        _;
    }

    event AgreementSigned(address party, uint256 signDate);

    function signAgreement() public onlyEitherParty {
        require(keccak256(abi.encodePacked(_state)) == keccak256("draft"), "Contract is not in draft state");

        if (msg.sender == address(partyA.name)) {
            partyA.signed = true;
        }
        if (msg.sender == address(partyB.name)) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            signDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            _state = "active";
            emit AgreementSigned(msg.sender, signDate);
        }
    }

    function recordFirstSale() public {
        require(keccak256(abi.encodePacked(_state)) == keccak256("active"), "Contract is not in active state");
        require(msg.sender == address(partyB.name), "Only PartyB can record first sale");
        require(block.timestamp <= endDate && firstSaleDate == 0, "Not within effective period or first sale already recorded");

        firstSaleDate = block.timestamp;
    }
    
    function checkMarketShare(uint256 marketShare) public {
        require(keccak256(abi.encodePacked(_state)) == keccak256("active"), "Contract is not in active state");
        require(msg.sender == address(partyA.name), "Only PartyA can check market share");
        require(firstSaleDate != 0 && block.timestamp > firstSaleDate, "First sale not recorded yet");

        if (marketShare < marketShareRequirement && remedyDate != 0) {
            remedyDate = block.timestamp;
        } else {
            marketShareAchieved = true;
        }
    }

    function checkRemedyPeriod(uint256 marketShare) public {
        require(keccak256(abi.encodePacked(_state)) == keccak256("active"), "Contract is not in active state");
        require(msg.sender == address(partyA.name), "Only PartyA can check remedy period");
        require(remedyDate != 0 && block.timestamp > remedyDate + 90 days, "Remedy period conditions not met");
        require(marketShare < marketShareRequirement, "Market share requirement met");

        terminationDate = block.timestamp;
        isTerminated = true;
        _state = "terminated";
    }

    function sellCompetitiveProduct(bool competitiveProduct) public {
        require(keccak256(abi.encodePacked(_state)) == keccak256("active"), "Contract is not in active state");
        require(msg.sender == address(partyB.name), "Only PartyB can sell competitive product");
        require(competitiveProduct, "Competitive product condition not met");

        terminationDate = block.timestamp;
        isTerminated = true;
        _state = "terminated";
    }

    function changeControl(bool controlChanged, bool competitor) public {
        require(keccak256(abi.encodePacked(_state)) == keccak256("active"), "Contract is not in active state");
        require(msg.sender == address(partyB.name), "Only PartyB can change control");
        require(controlChanged && competitor, "Control or competitor condition not met");

        terminationDate = block.timestamp;
        isTerminated = true;
        _state = "terminated";
    }

    function payRoyalty(uint256 saleAmount) public payable {
        require(keccak256(abi.encodePacked(_state)) == keccak256("active"), "Contract is not in active state");
        require(msg.sender == address(partyB.name), "Only PartyB can pay royalty");
        require(block.timestamp >= executionDate, "Execution date condition not met");
        
        uint256 royalty;
        if (firstSaleDate == 0) {
            firstSaleDate = block.timestamp;
            royalty = (saleAmount * royaltyRatePreSale) / 100;
        } else {
            royalty = (saleAmount * royaltyRatePostSale) / 100;
        }

        require(msg.value >= royalty, "Insufficient funds for royalty");
        payable(IPRights).transfer(royalty);
    }

    function conductAudit() public {
        require(keccak256(abi.encodePacked(_state)) == keccak256("active"), "Contract is not in active state");
        require(msg.sender == address(partyA.name), "Only PartyA can conduct audit");
        require(block.timestamp >= executionDate && block.timestamp <= endDate, "Within effective period and after execution date");

        auditStatus = true;
    }

    function createJointInvention() public onlyEitherParty {
        require(keccak256(abi.encodePacked(_state)) == keccak256("active"), "Contract is not in active state");
        require(block.timestamp >= executionDate && block.timestamp <= endDate, "Within effective period and after execution date");

        jointInventions = true;
        // Logic to grant non-exclusive, royalty-free, global license to both parties will depend on the specific application context
    }

    function notifyTermination() public onlyEitherParty {
        require(keccak256(abi.encodePacked(_state)) == keccak256("active"), "Contract is not in active state");
        require(block.timestamp <= endDate - terminationNoticePeriod && 
                block.timestamp >= firstSaleDate + 365 days, "Notification period conditions not met");

        terminationNoticeDate = block.timestamp;
    }

    function terminateAgreement() public {
        require(keccak256(abi.encodePacked(_state)) == keccak256("active"), "Contract is not in active state");
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Cannot terminate agreement: conditions not met");

        terminationDate = block.timestamp;
        isTerminated = true;
        _state = "terminated";
    }

    function grantTrademarkLicense() public {
        require(keccak256(abi.encodePacked(_state)) == keccak256("terminated"), "Contract is not in terminated state");
        require(msg.sender == address(partyB.name), "Only PartyB can grant trademark license");
        require(isTerminated && !trademarkLicenseGranted, "Trademark license conditions not met");

        trademarkLicenseGranted = true;
        // Logic to grant trademark license to partyA depends on specific application context
    }

    function transferBiologicsLicense() public {
        require(keccak256(abi.encodePacked(_state)) == keccak256("terminated"), "Contract is not in terminated state");
        require(msg.sender == address(partyB.name), "Only PartyB can transfer biologics license");
        require(block.timestamp <= terminationDate + 30 days, "Action within 30 days of termination date");

        biologicsLicense = address(partyA.name);
    }

    function handleInventory(string memory inventoryDecision, uint256 inventoryQuantity) public {
        require(keccak256(abi.encodePacked(_state)) == keccak256("terminated"), "Contract is not in terminated state");
        require(msg.sender == address(partyB.name), "Only PartyB can handle inventory");

        if (block.timestamp <= terminationDate + 45 days) {
            if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256("sell")) {
                // allow PartyB to continue sales for 45 days
                // Logic required to handle sales, potentially outside the contract
                inventoryStatus = "expired";
            } else if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256("transfer")) {
                uint256 transferAmount = inventoryQuantity * costPrice;
                require(address(this).balance >= transferAmount, "Insufficient balance for transfer");
                payable(IPRights).transfer(transferAmount);
                inventoryStatus = "transferred";
            }
        }
    }

    function poachEmployee(bool isHiredEmployee) public onlyEitherParty {
        require(keccak256(abi.encodePacked(_state)) == keccak256("active"), "Contract is not in active state");
        require(block.timestamp <= executionDate + 8 * 365 days, "Action within 8 years of execution date");
        require(isHiredEmployee, "No-poach clause violation condition not met");

        violationDate = block.timestamp;
        violationDetails = true; // Change to record details of the violation such as "Violation of no-poach clause"    
        _state = "violated";
    }
}  

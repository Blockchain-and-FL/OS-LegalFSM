pragma solidity ^0.8.0;

contract Agreement {
    // State definitions
    enum State { draft, active, terminated, violated }

    // Contract variables
    address public partyA;
    address public partyB;
    bool public partyASigned;
    bool public partyBSigned;
    uint public executionDate;
    uint public signDate;
    uint public effectivePeriod;
    bool public isTerminated;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public marketShareRequirement;
    bool public marketShareAchieved;
    bool public competitiveProductSold;
    bool public controlChange;
    bool public isCompetitor;
    string public IPRights;
    bool public transferStatus;
    bool public auditStatus;
    uint public royaltyRatePreSale;
    uint public royaltyRatePostSale;
    uint public firstSaleDate;
    bool public minimumResourceCommitment;
    bool public jointInventions;
    bool public trademarkLicenseGranted;
    address public biologicsLicense;
    uint public costPrice;
    uint public remedyDate;

    // Event definitions
    event SignAgreement(address indexed party);
    event RecordFirstSale();
    event CheckMarketShare(bool marketShareAchieved);
    event CheckRemedyPeriod(uint remedyDate);
    event SellCompetitiveProduct();
    event ChangeControl();
    event PayRoyalty(uint amount);
    event ConductAudit();
    event CreateJointInvention();
    event GrantTrademarkLicense();
    event NotifyTermination(uint terminationNoticeDate);
    event TerminateAgreement(uint terminationDate);
    event TransferBiologicsLicense();
    event HandleInventory(string inventoryDecision, uint inventoryQuantity);
    event PoachEmployee(uint violationDate);

    // State transitions
    State public currentState;

    constructor(string memory _partyAName, string memory _partyBName) {
        partyA = payable(strToAddress(_partyAName));
        partyB = payable(strToAddress(_partyBName));
        executionDate = uint(keccak256(abi.encodePacked("2019-11-02"))) * 1 seconds;
        effectivePeriod = 5 * 365 days;
        terminationNoticePeriod = 18  * 30 days;
        marketShareRequirement = 20;
        royaltyRatePreSale = 10;
        royaltyRatePostSale = 15;
        costPrice = 500;
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            signDate = block.timestamp;
            uint endDate = executionDate + effectivePeriod;
        }
        emit SignAgreement(msg.sender);
        currentState = State.active;
        emit StateTransition(State.draft, State.active);
    }

    function recordFirstSale() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= executionDate + effectivePeriod, "First sale date is null.");
        firstSaleDate = block.timestamp;
        emit RecordFirstSale(firstSaleDate);
    }

    function checkMarketShare(uint _marketShare) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > firstSaleDate, "After first sale date.");
        if (_marketShare < marketShareRequirement && remedyDate != 0) {
            remedyDate = block.timestamp;
        } else {
            marketShareAchieved = true;
        }
        emit CheckMarketShare(marketShareAchieved);
    }

    function checkRemedyPeriod(uint _marketShare) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > remedyDate + 3  * 30 days, "After 3 months of remedy date.");
        require(_marketShare < marketShareRequirement, "Market share requirement not met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit CheckRemedyPeriod(terminationDate);
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
    }

    function sellCompetitiveProduct(bool _competitiveProductSold) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(_competitiveProductSold, "Competitive product sold.");
        isTerminated = true;
        terminationDate = block.timestamp;
        emit SellCompetitiveProduct();
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
    }

    function changeControl(bool _controlChanged, bool _isCompetitor) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(_controlChanged && _isCompetitor, "Control changed and competitor.");
        isTerminated = true;
        terminationDate = block.timestamp;
        emit ChangeControl();
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
    }

    function payRoyalty(uint _saleAmount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > executionDate, "After execution date.");
        if (firstSaleDate == 0) {
            firstSaleDate = block.timestamp;
            uint royalty = _saleAmount * royaltyRatePreSale / 100;
            safeTransfer(payable(partyA), royalty);
        } else {
            uint royalty = _saleAmount * royaltyRatePostSale / 100;
            safeTransfer(payable(partyA), royalty);
        }
        emit PayRoyalty(_saleAmount);
    }

    function conductAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > executionDate && block.timestamp <= executionDate + effectivePeriod, "Within effective period.");
        auditStatus = true;
        emit ConductAudit();
    }

    function createJointInvention() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > executionDate && block.timestamp <= executionDate + effectivePeriod, "Within effective period.");
        jointInventions = true;
        // Grant non-exclusive, royalty-free, global license to both parties
        emit CreateJointInvention();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <  signDate + effectivePeriod - terminationNoticePeriod&& block.timestamp > 12 months +  firstSaleDate, "Before termination notice period.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination(terminationNoticeDate);
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < signDate + effectivePeriod && terminationNoticeDate != 0, "Before end date and termination notice date.");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit TerminateAgreement(terminationDate);
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
    }

    function grantTrademarkLicense() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(!trademarkLicenseGranted, "Trademark license already granted.");
        trademarkLicenseGranted = true;
        // Grant trademark license to partyA
        emit GrantTrademarkLicense();
    }

    function transferBiologicsLicense() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= terminationDate + 30 days, "Within 30 days of termination date.");
        biologicsLicense = payable(partyA);
        emit TransferBiologicsLicense();
    }

    function handleInventory(string memory _inventoryDecision, uint _inventoryQuantity) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        if (block.timestamp <= terminationDate + 45 days) {
            if (keccak256(abi.encodePacked(_inventoryDecision)) == keccak256(abi.encodePacked("sell"))) {
                // Allow partyB to continue sales for 45 days
                // After 45 days, update inventoryStatus to "expired"
            } else if (keccak256(abi.encodePacked(_inventoryDecision)) == keccak256(abi.encodePacked("transfer"))) {
                safeTransfer(payable(partyA), _inventoryQuantity * costPrice);
                // Update inventoryStatus to "transferred"
            }
        }
        emit HandleInventory(_inventoryDecision, _inventoryQuantity);
    }

    function poachEmployee(bool _isHiredEmployee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= executionDate + 8 years, "Within 8 years of execution date.");
        require(_isHiredEmployee, "Is hired employee.");
        uint violationDate = block.timestamp;
        // Update violationDetails to "Violation of no-poach clause"
        emit PoachEmployee(violationDate);
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
    }

    // Helper functions
    function strToAddress(string memory _str) internal returns (address) {
        bytes memory tmp = bytes(_str);
        uint160 iaddr = uint160(uint(keccak256(abi.encodePacked(_str))));
        address addr = address(iaddr);
        return addr;
    }

    function safeTransfer(address payable _recipient, uint _amount) internal {
        (bool success, ) = _recipient.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}

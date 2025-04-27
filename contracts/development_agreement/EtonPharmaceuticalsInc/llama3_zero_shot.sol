pragma solidity ^0.8.0;

contract PharmaceuticalAgreement {
    // State variables
    address public partyA;
    address public partyB;
    bool public partyASigned;
    bool public partyBSigned;
    uint public fdaDeadline;
    uint public royaltyRate; // 15% as a decimal value (e.g., 0.15)
    uint public executionDate;
    uint public netSalesRoyaltyFloor; // $15000 as a wei value
    uint public calculationInterval; // 120 days as a seconds value
    address public licenseOwnership;
    uint public terminationNoticePeriod; // 180 days as a seconds value
    bool public supplyAgreementSigned;
    bool public fdaApplicationAccepted;
    uint public royalty;
    uint public nextCalculationDate;
    uint public effectiveDate;
    uint public endDate;
    bool public breachFlag;
    string public breachReason;
    uint public damageFee;
    uint public developedProducts;

    // Events
    event SignContract(address indexed party);
    event PendingCondition1();
    event PendingCondition2();
    event SignSupplyAgreement();
    event AcceptFDAApplication();
    event FinalizeConditions();
    event PeriodicCalculateRoyalty(uint royalty);
    event TerminateContract();
    event ContractExpiration();
    event BreachContract(string reason, uint damageFee);
    event EnforceExclusivity(uint developedProducts);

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
    constructor() {
        partyA = address("Aucta Pharmaceuticals, Inc.");
        partyB = address("Eton Pharmaceuticals, Inc.");
        partyASigned = false;
        partyBSigned = false;
        fdaDeadline = 1567401600; // September 2, 2019 as a Unix timestamp
        royaltyRate = 0.15 * 1e18; // 15% as a decimal value
        executionDate = 0;
        netSalesRoyaltyFloor = 15000 * 1e18; // $15000 as a wei value
        calculationInterval = 120 days;
        licenseOwnership = partyB;
        terminationNoticePeriod = 180 days;
        supplyAgreementSigned = false;
        fdaApplicationAccepted = false;
        royalty = 0;
        nextCalculationDate = 0;
        effectiveDate = 0;
        endDate = 0;
        breachFlag = false;
        breachReason = "";
        damageFee = 0;
        developedProducts = 0;
    }

    // State transitions
    function signContractByParty() public onlyEitherParty {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
        }
        emit SignContract(msg.sender);
    }

    function pendingCondition1() public {
        // No actions or guards, just transition to next state
        emit PendingCondition1();
    }

    function pendingCondition2() public {
        // No actions or guards, just transition to next state
        emit PendingCondition2();
    }

    function signSupplyAgreement() public {
        require(block.timestamp - executionDate <= 45 days, "Supply agreement must be signed within 45 days");
        supplyAgreementSigned = true;
        emit SignSupplyAgreement();
    }

    function acceptFDAApplication() public {
        require(block.timestamp <= fdaDeadline, "FDA application must be accepted before deadline");
        fdaApplicationAccepted = true;
        emit AcceptFDAApplication();
    }

    function finalizeConditions() public {
        require(supplyAgreementSigned && fdaApplicationAccepted, "Both supply agreement and FDA application must be accepted");
        effectiveDate = block.timestamp;
        emit FinalizeConditions();
    }

    function periodicCalculateRoyalty(uint salesAmount) public {
        require(salesAmount > netSalesRoyaltyFloor, "Sales amount must be above royalty floor");
        require(block.timestamp <= nextCalculationDate, "Royalty calculation must be done before next calculation date");
        royalty = (salesAmount * royaltyRate) / 1e18;
        payable(partyB).transfer(royalty);
        nextCalculationDate = block.timestamp + calculationInterval;
        emit PeriodicCalculateRoyalty(royalty);
    }

    function terminateContract() public onlyPartyB {
        require(block.timestamp - effectiveDate >= terminationNoticePeriod, "Contract must be terminated after notice period");
        endDate = block.timestamp;
        emit TerminateContract();
    }

    function contractExpiration() public {
        require(block.timestamp >= endDate, "Contract must have expired");
        licenseOwnership = partyA;
        endDate = block.timestamp;
        emit ContractExpiration();
    }

    function breachContract(string memory reason, uint damageFeeValue) public onlyEitherParty {
        require(breachFlag, "Breach flag must be set");
        breachReason = reason;
        damageFee = damageFeeValue;
        licenseOwnership = partyA;
        endDate = block.timestamp;
        emit BreachContract(reason, damageFeeValue);
    }

    function enforceExclusivity(uint products) public {
        require(block.timestamp - endDate <= 2 * 365 days, "Exclusivity must be enforced within 2 years");
        require(products > 2, "At least 2 developed products are required");
        emit EnforceExclusivity(products);
    }
}

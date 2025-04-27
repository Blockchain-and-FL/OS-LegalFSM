pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    uint private executionDate;
    uint private endDate;
    bool private isRenewed;
    uint private renewPeriod;
    uint private terminationNoticePeriod;
    uint private terminationNoticeDate;
    uint private terminationDate;
    uint private defaultTraffic;
    uint private nonDefaultTraffic;
    uint private partyARevenueShare;
    uint private revenueShareDefault;
    uint private revenueShareNonDefault;
    bool private isTerminated;
    bool private isViolated;
    string private violationDetails;
    uint private violationDate;
    uint private threshold;

    // Events
    event SignAgreement(address indexed party);
    event RenewDecision(bool decision);
    event BreachContractNotice(uint revenueShare);
    event BreachContract();
    event RevenueShareCalculation(uint defaultTraffic, uint nonDefaultTraffic);
    event MisuseInformation(string details);
    event TransferViolation(string details);
    event Termination();

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only Party A can perform this action");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only Party B can perform this action");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only either Party A or Party B can perform this action");
        _;
    }

    // Constructor
    constructor() {
        partyA = address("Beike Internet Security Technology Co., Ltd.");
        partyB = address("Baidu Online Network Technology (Beijing) Co., Ltd.");
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        endDate = 1388428800; // 2013-05-01
        isRenewed = false;
        renewPeriod = 30 days * 12;
        terminationNoticePeriod = 30 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        defaultTraffic = 0;
        nonDefaultTraffic = 0;
        partyARevenueShare = 0;
        revenueShareDefault = 0;
        revenueShareNonDefault = 0;
        isTerminated = false;
        isViolated = false;
        violationDetails = "";
        violationDate = 0;
        threshold = 50000;
    }

    // State transitions
    function signAgreement() public onlyEitherParty {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
        }
        emit SignAgreement(msg.sender);
    }

    function renewDecision(bool decision) public onlyEitherParty {
        require(block.timestamp < endDate - terminationNoticePeriod, "Renewal decision must be made before 30 days of end date");
        require(!isTerminated, "Contract is already terminated");
        if (decision) {
            isRenewed = true;
            endDate += renewPeriod;
        } else {
            isTerminated = true;
            terminationDate = block.timestamp;
            emit Termination();
        }
        emit RenewDecision(decision);
    }

    function breachContractNotice(uint revenueShare) public onlyPartyA {
        partyARevenueShare = revenueShare;
        emit BreachContractNotice(revenueShare);
    }

    function breachContract() public onlyPartyA {
        require(partyARevenueShare > 0, "Revenue share must be set");
        isViolated = true;
        violationDate = block.timestamp;
        // Transfer 30% of revenue share to party A
        payable(partyA).transfer(partyARevenueShare * 3 / 10);
        emit BreachContract();
    }

    function revenueShareCalculation(uint defaultTraffic, uint nonDefaultTraffic) public {
        if (defaultTraffic < threshold) {
            revenueShareDefault = 5;
            revenueShareNonDefault = 8;
        } else {
            revenueShareDefault = 10;
            revenueShareNonDefault = 16;
        }
        emit RevenueShareCalculation(defaultTraffic, nonDefaultTraffic);
    }

    function misuseInformation(bool commercialUse) public onlyPartyA {
        require(commercialUse, "Commercial use must be true");
        isViolated = true;
        violationDate = block.timestamp;
        violationDetails = "Commercial use of Party B's information";
        emit MisuseInformation(violationDetails);
    }

    function transferViolation(bool thirdPartyTransfer) public onlyPartyA {
        require(thirdPartyTransfer, "Third party transfer must be true");
        isViolated = true;
        violationDate = block.timestamp;
        violationDetails = "Transfer of rights to third party";
        emit TransferViolation(violationDetails);
    }
}

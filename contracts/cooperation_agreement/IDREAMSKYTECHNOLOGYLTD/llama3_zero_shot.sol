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
    bool private isTerminated;
    string private violationDetails;
    uint private violationDate;
    bool private competitorAdvertisement;
    bool private transferRequest;
    bool private transferApproval;
    uint private performanceBond;
    uint private violationCount;
    uint private totalRevenue;
    uint private badDebtRate;
    uint private feeCollectionRate;
    uint private loss;
    bool private partyBExitGracePeriodStatus;
    bool private partyBNotifyChange;

    // Events
    event SignAgreement(address indexed party);
    event ContractRenewal(bool renewed);
    event BreachAdvertisement(string details);
    event BusinessChangeNotification(bool changed);
    event TransferContract(bool approved);
    event RevenueSettlement(uint revenue);
    event BreachContract(string details);
    event Termination(uint terminationDate);

    // Modifiers
    modifier onlyPartyA {
        require(msg.sender == partyA, "Only Party A can call this function");
        _;
    }

    modifier onlyPartyB {
        require(msg.sender == partyB, "Only Party B can call this function");
        _;
    }

    // Constructor
    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        endDate = 0;
        isRenewed = false;
        renewPeriod = 365 days;
        terminationNoticePeriod = 30 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        isTerminated = false;
        violationDetails = "";
        violationDate = 0;
        competitorAdvertisement = false;
        transferRequest = false;
        transferApproval = false;
        performanceBond = 0;
        violationCount = 0;
        totalRevenue = 0;
        badDebtRate = 0;
        feeCollectionRate = 0;
        loss = 0;
        partyBExitGracePeriodStatus = false;
        partyBNotifyChange = false;
    }

    // Functions
    function signAgreement() public {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            endDate = executionDate + renewPeriod;
        }
        emit SignAgreement(msg.sender);
    }

    function contractRenewalCheck(bool renewDecision) public {
        require(block.timestamp < endDate && !isTerminated && !isRenewed, "Invalid state for contract renewal");
        if (renewDecision) {
            isRenewed = true;
            endDate += renewPeriod;
        } else {
            isTerminated = true;
            terminationDate = block.timestamp;
            emit Termination(terminationDate);
        }
        emit ContractRenewal(renewDecision);
    }

    function breachAdvertisement(bool competitorAd) public {
        require(competitorAd, "Competitor advertisement breach");
        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        emit BreachAdvertisement(violationDetails);
    }

    function businessChangeNotification(bool businessChange) public onlyPartyB {
        require(businessChange, "Business change notification");
        partyBNotifyChange = true;
        partyBExitGracePeriodStatus = true;
        emit BusinessChangeNotification(businessChange);
    }

    function transferContract(bool transferReq, bool transferApp, uint lossAmount) public onlyPartyB {
        require(transferReq && !transferApp, "Invalid transfer request");
        violationDate = block.timestamp;
        violationDetails = "Transfer without Party A's consent";
        isTerminated = true;
        transfer(lossAmount);
        emit TransferContract(transferApp);
    }

    function revenueSettlement(uint revenueAmount, uint badDebtRateAmount, uint feeCollectionRateAmount) public onlyPartyA {
        require(revenueAmount > 0, "Invalid revenue amount");
        if (feeCollectionRateAmount > 15) {
            feeCollectionRateAmount = 15;
        }
        uint partyBRevenue = revenueAmount * (1 - badDebtRateAmount - feeCollectionRateAmount) * 70 / 100;
        uint partyARevenue = revenueAmount * (1 - badDebtRateAmount - feeCollectionRateAmount) * 30 / 100;
        emit RevenueSettlement(partyBRevenue);
    }

    function breachContract(bool violationOccurred) public onlyPartyB {
        require(violationOccurred, "Contract breach");
        violationDetails = "Contract breach";
        performanceBond += 5000;
        violationCount++;
        if (violationCount >= 3) {
            isTerminated = true;
            terminationDate = block.timestamp;
            transfer(performanceBond);
            emit Termination(terminationDate);
        }
        emit BreachContract(violationDetails);
    }
}

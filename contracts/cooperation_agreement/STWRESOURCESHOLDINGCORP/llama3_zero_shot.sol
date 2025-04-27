pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address public partyA;
    address public partyB;
    bool public partyASigned;
    bool public partyBSigned;
    uint public executionDate;
    uint public endDate;
    bool public isRenewed;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    uint public royaltyCOFS;
    uint public royaltyOther;
    bool public CRAProductionOption;
    uint public CRAProductionOptionDeadline;
    uint public monthlyRoyaltyPayment;
    uint public monthlyRoyaltyPeriodLimit;
    uint public postWellStudyCompletionDate;
    uint public minProductionRate;
    uint public wellConstructionDeadline;
    bool public isReimbursed;
    bool public criticalCriterionMet;
    bool public waterConveyanceTransferred;
    bool public insuranceProvided;

    // Events
    event SignAgreement(address indexed party);
    event ContractRenewal();
    event NotifyTermination();
    event TerminateAgreement();
    event ExerciseCRAProductionOption();
    event CalculateRoyaltyLocal(uint royaltyAmount);
    event CalculateRoyaltyOther(uint royaltyAmount);
    event ValidateProductionRate();
    event ProvideInsurance();
    event UnilateralTerminationByCOFS(uint reimbursePartyBCost);

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only party A can call this function");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only party B can call this function");
        _;
    }

    // Constructor
    constructor() {
        partyA = address("City of Fort Stockton");
        partyB = address("STW Resources Holding Corp");
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        endDate = 0;
        isRenewed = false;
        renewPeriod = 1 * 365 days;
        terminationNoticePeriod = 60 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        isTerminated = false;
        royaltyCOFS = 17;
        royaltyOther = 7;
        CRAProductionOption = false;
        CRAProductionOptionDeadline = 0;
        monthlyRoyaltyPayment = 500;
        monthlyRoyaltyPeriodLimit = 3 * 365 days;
        postWellStudyCompletionDate = 0;
        minProductionRate = 1200;
        wellConstructionDeadline = 0;
        isReimbursed = false;
        criticalCriterionMet = false;
        waterConveyanceTransferred = false;
        insuranceProvided = false;
    }

    // FSM transitions
    function signAgreement() public {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            endDate = executionDate + 30 * 365 days;
        }
        emit SignAgreement(msg.sender);
    }

    function contractRenewalCheck() public {
        if (block.timestamp > endDate && !isTerminated) {
            isRenewed = true;
            endDate = endDate + renewPeriod;
            emit ContractRenewal();
        }
    }

    function notifyTermination() public {
        if (block.timestamp > endDate - terminationNoticePeriod && !isTerminated) {
            terminationNoticeDate = block.timestamp;
            emit NotifyTermination();
        }
    }

    function terminateAgreement() public {
        if (block.timestamp < endDate && terminationNoticeDate != 0) {
            terminationDate = block.timestamp;
            isTerminated = true;
            emit TerminateAgreement();
        }
    }

    function exerciseCRAProductionOption() public onlyPartyB {
        if (block.timestamp < CRAProductionOptionDeadline) {
            CRAProductionOption = true;
            wellConstructionDeadline = block.timestamp + 365 days;
            emit ExerciseCRAProductionOption();
        }
    }

    function calculateRoyaltyLocal(uint localSalesRevenue) public onlyPartyB {
        if (!CRAProductionOption) {
            uint royaltyAmount = localSalesRevenue * royaltyCOFS / 1000;
            payable(partyA).transfer(royaltyAmount);
            emit CalculateRoyaltyLocal(royaltyAmount);
        }
    }

    function calculateRoyaltyOther(uint otherSalesRevenue) public onlyPartyB {
        if (!CRAProductionOption) {
            uint royaltyAmount = otherSalesRevenue * royaltyOther / 1000;
            payable(partyA).transfer(royaltyAmount);
            emit CalculateRoyaltyOther(royaltyAmount);
        }
    }

    function validateProductionRate(uint actualProductionRate) public onlyPartyB {
        if (actualProductionRate >= minProductionRate) {
            criticalCriterionMet = true;
            emit ValidateProductionRate();
        }
    }

    function provideInsurance() public onlyPartyB {
        if (block.timestamp > executionDate) {
            insuranceProvided = true;
            emit ProvideInsurance();
        }
    }

    function unilateralTerminationByCOFS(uint reimbursePartyBCost) public onlyPartyA {
        if (!isTerminated) {
            payable(partyB).transfer(reimbursePartyBCost);
            isTerminated = true;
            emit UnilateralTerminationByCOFS(reimbursePartyBCost);
        }
    }
}

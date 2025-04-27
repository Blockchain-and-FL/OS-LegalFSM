pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, completed }
    State public currentState;

    address public partyA;
    address public partyB;

    string public partyAName;
    string public partyBName;

    bool public partyASigned;
    bool public partyBSigned;

    uint public executionDate;
    uint public endDate;
    uint public effectivePeriod;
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

    event SignAgreement();
    event ContractRenewalCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event ExerciseCRAProductionOption();
    event CalculateRoyaltyLocal(uint royaltyAmount);
    event CalculateRoyaltyOther(uint royaltyAmount);
    event ValidateProductionRate();
    event ProvideInsurance();
    event UnilateralTerminationByCOFS();
    event StateTransition(State from, State to);

    constructor() {
        partyAName = "City of Fort Stockton";
        partyBName = "STW Resources Holding Corp";
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        effectivePeriod = 30 * 365 days;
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
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
        }
        currentState = State.active;
        emit SignAgreement();
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= endDate && !isTerminated, "Contract renewal check failed.");
        isRenewed = true;
        endDate += renewPeriod;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= endDate - terminationNoticePeriod, "Termination notice period not met.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Termination conditions not met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit TerminateAgreement();
        emit StateTransition(State.active, State.terminated);
    }

    function exerciseCRAProductionOption() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= CRAProductionOptionDeadline, "CRA production option deadline not met.");
        CRAProductionOption = true;
        wellConstructionDeadline = block.timestamp + 365 days;
        emit ExerciseCRAProductionOption();
    }

    function calculateRoyaltyLocal(uint localSalesRevenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(!CRAProductionOption, "CRA production option is active.");
        uint royaltyAmount = localSalesRevenue * royaltyCOFS / 1000;
        safeTransfer(payable(partyA), royaltyAmount);
        emit CalculateRoyaltyLocal(royaltyAmount);
    }

    function calculateRoyaltyOther(uint otherSalesRevenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(!CRAProductionOption, "CRA production option is active.");
        uint royaltyAmount = otherSalesRevenue * royaltyOther / 1000;
        safeTransfer(payable(partyA), royaltyAmount);
        emit CalculateRoyaltyOther(royaltyAmount);
    }

    function validateProductionRate(uint actualProductionRate) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(actualProductionRate >= minProductionRate, "Production rate not met.");
        criticalCriterionMet = true;
        emit ValidateProductionRate();
    }

    function provideInsurance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= executionDate, "Insurance provision not met.");
        insuranceProvided = true;
        emit ProvideInsurance();
    }

    function unilateralTerminationByCOFS(uint reimbursePartyBCost) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        safeTransfer(payable(partyB), reimbursePartyBCost);
        currentState = State.terminated;
        emit UnilateralTerminationByCOFS();
        emit StateTransition(State.active, State.terminated);
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

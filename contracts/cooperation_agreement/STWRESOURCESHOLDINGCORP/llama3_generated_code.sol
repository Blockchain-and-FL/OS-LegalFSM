pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated }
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

    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event exercise_cra_production_option();
    event calculate_royalty_local(uint royaltyAmount);
    event calculate_royalty_other(uint royaltyAmount);
    event validate_production_rate();
    event provide_insurance();
    event unilateral_termination_by_cofs();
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
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
        currentState = State.active;
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= endDate && !isTerminated, "Invalid state transition.");
        isRenewed = true;
        endDate += renewPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= endDate - terminationNoticePeriod, "Invalid state transition.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Invalid state transition.");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
        currentState = State.terminated;
    }

    function exerciseCRAProductionOption() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= CRAProductionOptionDeadline, "Invalid state transition.");
        CRAProductionOption = true;
        wellConstructionDeadline = block.timestamp + 365 days;
        emit exercise_cra_production_option();
    }

    function calculateRoyaltyLocal(uint localSalesRevenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(!CRAProductionOption, "Invalid state transition.");
        uint royaltyAmount = localSalesRevenue * royaltyCOFS / 1000;
        safeTransfer(payable(partyA), royaltyAmount);
        emit calculate_royalty_local(royaltyAmount);
    }

    function calculateRoyaltyOther(uint otherSalesRevenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(!CRAProductionOption, "Invalid state transition.");
        uint royaltyAmount = otherSalesRevenue * royaltyOther / 1000;
        safeTransfer(payable(partyA), royaltyAmount);
        emit calculate_royalty_other(royaltyAmount);
    }

    function validateProductionRate(uint actualProductionRate) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(actualProductionRate >= minProductionRate, "Invalid state transition.");
        criticalCriterionMet = true;
        emit validate_production_rate();
    }

    function provideInsurance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= executionDate, "Invalid state transition.");
        insuranceProvided = true;
        emit provide_insurance();
    }

    function unilateralTerminationByCOFS(uint reimbursePartyBCost) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        safeTransfer(payable(partyB), reimbursePartyBCost);
        isTerminated = true;
        emit unilateral_termination_by_cofs();
        emit StateTransition(State.active, State.terminated);
        currentState = State.terminated;
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        recipient.transfer(amount);
    }
}

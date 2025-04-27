pragma solidity ^0.8.0;

contract Agreement {

    // State enum
    enum State { draft, active, terminated, completed }
    State public currentState;

    // Parties
    address public partyA;
    address public partyB;

    // Contract variables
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

    // Event definitions
    event sign_agreement(address party);
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event exercise_cra_production_option();
    event calculate_royalty_local(uint royaltyAmount);
    event calculate_royalty_other(uint royaltyAmount);
    event validate_production_rate();
    event provide_insurance();
    event unilateral_termination_by_cofs(uint reimbursePartyBCost);
    event StateTransition(State from, State to);

    // Constructor
    constructor() public {
        currentState = State.draft;
        partyA = payable(address("City of Fort Stockton"));
        partyB = payable(address("STW Resources Holding Corp"));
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

    // Transition functions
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
            endDate = executionDate + 30 * 365 days;
        }
        currentState = State.active;
        emit sign_agreement(msg.sender);
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= endDate && !isTerminated, "Condition not met.");
        isRenewed = true;
        endDate += renewPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Condition not met.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0 && block.timestamp <= endDate, "Condition not met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function exerciseCRAProductionOption() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= CRAProductionOptionDeadline, "Condition not met.");
        CRAProductionOption = true;
        wellConstructionDeadline = block.timestamp + 365 days;
        emit exercise_cra_production_option();
    }

    function calculateRoyaltyLocal(uint localSalesRevenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(!CRAProductionOption, "Condition not met.");
        uint royaltyAmount = localSalesRevenue * royaltyCOFS / 1000;
        safeTransfer(partyA, royaltyAmount);
        emit calculate_royalty_local(royaltyAmount);
    }

    function calculateRoyaltyOther(uint otherSalesRevenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(!CRAProductionOption, "Condition not met.");
        uint royaltyAmount = otherSalesRevenue * royaltyOther / 1000;
        safeTransfer(partyA, royaltyAmount);
        emit calculate_royalty_other(royaltyAmount);
    }

    function validateProductionRate(uint actualProductionRate) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(actualProductionRate >= minProductionRate, "Condition not met.");
        criticalCriterionMet = true;
        emit validate_production_rate();
    }

    function provideInsurance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= executionDate, "Condition not met.");
        insuranceProvided = true;
        emit provide_insurance();
    }

    function unilateralTerminationByCOFS(uint reimbursePartyBCost) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        safeTransfer(partyB, reimbursePartyBCost);
        currentState = State.terminated;
        emit unilateral_termination_by_cofs(reimbursePartyBCost);
        emit StateTransition(State.active, State.terminated);
    }

    // Safe transfer function
    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

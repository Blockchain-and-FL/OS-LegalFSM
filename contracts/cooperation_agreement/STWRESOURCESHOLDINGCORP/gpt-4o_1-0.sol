// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }
    
    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isRenewed;
    bool public isTerminated;
    bool public CRAProductionOption;
    uint256 public CRAProductionOptionDeadline;
    uint256 public royaltyCOFS = 170; // Representing 17% as 170 for base 1000
    uint256 public royaltyOther = 70; // Representing 7% as 70 for base 1000
    uint256 public monthlyRoyaltyPayment = 500;
    uint256 public wellConstructionDeadline;
    bool public criticalCriterionMet;
    bool public waterConveyanceTransferred;
    bool public insuranceProvided;
    uint256 public constant effectivePeriod = 30 * 365 days;
    uint256 public constant renewPeriod = 1 * 365 days;
    uint256 public constant terminationNoticePeriod = 60 days;
    uint256 public constant minProductionRate = 1200; // GPM

    event SignAgreement(address indexed initiator);
    event StateTransition(State from, State to);
    event ContractRenewalCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event ExerciseCRAProductionOption();
    event CalculateRoyaltyLocal(uint256 revenue);
    event CalculateRoyaltyOther(uint256 revenue);
    event ValidateProductionRate(uint256 actualRate);
    event ProvideInsurance();
    event UnilateralTerminationByCOFS(uint256 reimburseAmount);

    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Unauthorized: Only City of Fort Stockton.");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized: Only STW Resources Holding Corp.");
        _;
    }

    modifier inState(State _state) {
        require(currentState == _state, "Invalid state for this action.");
        _;
    }

    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party({
            name: "City of Fort Stockton",
            wallet: _partyAWallet,
            signed: false
        });
        partyB = Party({
            name: "STW Resources Holding Corp",
            wallet: _partyBWallet,
            signed: false
        });
        currentState = State.Draft;
    }

    function signAgreement() public inState(State.Draft) {
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        }
        if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit SignAgreement(msg.sender);
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck() public inState(State.Active) {
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met.");
        isRenewed = true;
        endDate += renewPeriod;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public inState(State.Active) {
        require(block.timestamp + terminationNoticePeriod >= endDate, "Too late for notice.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public inState(State.Active) {
        require(block.timestamp <= endDate, "Too late to terminate.");
        require(terminationNoticeDate != 0, "Need prior notice to terminate.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function exerciseCRAProductionOption() public onlyPartyB inState(State.Active) {
        require(block.timestamp < CRAProductionOptionDeadline, "Past CRA production option deadline.");
        CRAProductionOption = true;
        wellConstructionDeadline = block.timestamp + 365 days;
        emit ExerciseCRAProductionOption();
    }

    function calculateRoyaltyLocal(uint256 localSalesRevenue) public onlyPartyB inState(State.Active) {
        require(!CRAProductionOption, "CRA Production Option has been exercised.");
        uint256 royaltyAmount = (localSalesRevenue * royaltyCOFS) / 1000;
        payable(partyA.wallet).transfer(royaltyAmount);
        emit CalculateRoyaltyLocal(localSalesRevenue);
    }

    function calculateRoyaltyOther(uint256 otherSalesRevenue) public onlyPartyB inState(State.Active) {
        require(!CRAProductionOption, "CRA Production Option has been exercised.");
        uint256 royaltyAmount = (otherSalesRevenue * royaltyOther) / 1000;
        payable(partyA.wallet).transfer(royaltyAmount);
        emit CalculateRoyaltyOther(otherSalesRevenue);
    }

    function validateProductionRate(uint256 actualProductionRate) public onlyPartyB inState(State.Active) {
        require(actualProductionRate >= minProductionRate, "Production rate below minimum.");
        criticalCriterionMet = true;
        emit ValidateProductionRate(actualProductionRate);
    }

    function provideInsurance() public onlyPartyB inState(State.Active) {
        require(block.timestamp > executionDate, "Execution not yet started.");
        insuranceProvided = true;
        emit ProvideInsurance();
    }

    function unilateralTerminationByCOFS(uint256 reimbursePartyBCost) public onlyPartyA inState(State.Active) {
        payable(partyB.wallet).transfer(reimbursePartyBCost);
        currentState = State.Terminated;
        emit UnilateralTerminationByCOFS(reimbursePartyBCost);
        emit StateTransition(State.Active, State.Terminated);
    }
}
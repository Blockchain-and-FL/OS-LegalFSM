// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint public executionDate;
    uint constant effectivePeriod = 30 * 365 days;
    bool public isRenewed;
    uint constant renewPeriod = 1 * 365 days;
    uint constant terminationNoticePeriod = 60 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    uint constant royaltyCOFS = 17;
    uint constant royaltyOther = 7;
    bool public CRAProductionOption;
    uint public CRAProductionOptionDeadline;
    uint constant monthlyRoyaltyPayment = 500;
    uint constant monthlyRoyaltyPeriodLimit = 3 * 365 days;
    uint public postWellStudyCompletionDate;
    uint constant minProductionRate = 1200; // GPM
    uint public wellConstructionDeadline;
    bool public isReimbursed;
    bool public criticalCriterionMet;
    bool public waterConveyanceTransferred;
    bool public insuranceProvided;
    uint public endDate;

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

    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Unauthorized: Not Party A");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized: Not Party B");
        _;
    }

    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA = Party("City of Fort Stockton", _partyAWallet, false);
        partyB = Party("STW Resources Holding Corp", _partyBWallet, false);
        currentState = State.Draft;
    }

    function signAgreement() public {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        } else {
            revert("Unauthorized party.");
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit SignAgreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > endDate, "Contract period not ended.");
        require(!isTerminated, "Contract is terminated.");

        isRenewed = true;
        endDate += renewPeriod;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp >= endDate - terminationNoticePeriod, "Termination notice period not reached.");

        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < endDate, "Contract period ended.");
        require(terminationNoticeDate != 0, "Termination notice not given.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function exerciseCRAProductionOption() public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < CRAProductionOptionDeadline, "CRA Production Option deadline passed.");

        CRAProductionOption = true;
        wellConstructionDeadline = block.timestamp + 365 days;
        emit ExerciseCRAProductionOption();
    }

    function calculateRoyaltyLocal(uint localSalesRevenue) public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(!CRAProductionOption, "CRA Production Option is active.");

        uint royaltyAmount = (localSalesRevenue * royaltyCOFS) / 1000;
        safeTransfer(partyA.wallet, royaltyAmount);
        emit CalculateRoyaltyLocal(royaltyAmount);
    }

    function calculateRoyaltyOther(uint otherSalesRevenue) public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(!CRAProductionOption, "CRA Production Option is active.");

        uint royaltyAmount = (otherSalesRevenue * royaltyOther) / 1000;
        safeTransfer(partyA.wallet, royaltyAmount);
        emit CalculateRoyaltyOther(royaltyAmount);
    }

    function validateProductionRate(uint actualProductionRate) public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(actualProductionRate >= minProductionRate, "Production rate below minimum.");

        criticalCriterionMet = true;
        emit ValidateProductionRate();
    }

    function provideInsurance() public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > executionDate, "Insurance provision period not started.");

        insuranceProvided = true;
        emit ProvideInsurance();
    }

    function unilateralTerminationByCOFS(uint reimbursePartyBCost) public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");

        safeTransfer(partyB.wallet, reimbursePartyBCost);
        currentState = State.Terminated;
        emit UnilateralTerminationByCOFS();
        emit StateTransition(State.Active, State.Terminated);
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        require(address(this).balance >= amount, "Insufficient balance.");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }

    receive() external payable {}
}
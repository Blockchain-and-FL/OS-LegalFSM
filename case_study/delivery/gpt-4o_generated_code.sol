// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, GoodsLoaded, InTransit, Arrived, PaymentPending, Penalized, Completed, Violated, Terminated }
    
    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }
    
    Party public partyA;
    Party public partyB;
    uint256 public effectiveDate;
    uint256 public endDate;
    uint256 public executionDate;
    uint256 public loadingDate;
    uint256 public departureDate;
    uint256 public arrivalDate;
    uint256 public terminateDate;
    uint256 public goodsCheckDate;
    uint256 public paymentDate;
    uint256 public violateDate;
    uint256 public amount = 8500 ether;  // Assuming the amount is in USD equivalent in ether
    uint256 public penaltyAmount;        // 10% of amount
    uint256 public expectedLoadingDate;
    bool public paid;
    State public currentState;

    event StateTransition(State from, State to);
    event SignAgreement();
    event LoadGoods();
    event DeliverGoods();
    event ConfirmArrival();
    event BreachArrivalTime();
    event CheckFail();
    event CheckSuccess();
    event MakePayment();
    event LatePayment();
    event BreachLatePayment();

    modifier onlyActor(address actor) {
        require(msg.sender == actor, "Unauthorized party.");
        _;
    }

    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA = Party("Green Logistics Inc.", _partyAWallet, false);
        partyB = Party("FastTrack Shipping Co.", _partyBWallet, false);
        effectiveDate = 1730313600; // 2024-10-27
        endDate = 1732425600;       // 2024-11-21
        expectedLoadingDate = 1730392800; // 2024-11-01
        paid = false;
        penaltyAmount = amount / 10;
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
        emit SignAgreement();

        if (partyA.signed && partyB.signed && block.timestamp >= effectiveDate && block.timestamp <= endDate) {
            executionDate = block.timestamp;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function loadGoods() public onlyActor(partyA.wallet) {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < expectedLoadingDate, "Loading date has passed.");
        loadingDate = block.timestamp;
        currentState = State.GoodsLoaded;
        emit LoadGoods();
        emit StateTransition(State.Active, State.GoodsLoaded);
    }

    function deliverGoods() public onlyActor(partyB.wallet) {
        require(currentState == State.GoodsLoaded, "Invalid state transition.");
        departureDate = block.timestamp;
        currentState = State.InTransit;
        emit DeliverGoods();
        emit StateTransition(State.GoodsLoaded, State.InTransit);
    }

    function confirmArrival() public onlyActor(partyB.wallet) {
        require(currentState == State.InTransit, "Invalid state transition.");
        require(block.timestamp <= loadingDate + 5 days, "Arrival time exceeded.");
        arrivalDate = block.timestamp;
        currentState = State.Arrived;
        emit ConfirmArrival();
        emit StateTransition(State.InTransit, State.Arrived);
    }

    function breachArrivalTime() public onlyActor(partyB.wallet) {
        require(currentState == State.InTransit, "Invalid state transition.");
        require(block.timestamp > loadingDate + 5 days, "Time for breach not yet met.");
        violateDate = block.timestamp;
        currentState = State.Violated;
        emit BreachArrivalTime();
        emit StateTransition(State.InTransit, State.Violated);
    }

    function checkFail(bool goodsCheck) public onlyActor(partyA.wallet) {
        require(currentState == State.Arrived, "Invalid state transition.");
        require(!goodsCheck, "Goods check passed.");
        terminateDate = block.timestamp;
        currentState = State.Terminated;
        emit CheckFail();
        emit StateTransition(State.Arrived, State.Terminated);
    }

    function checkSuccess(bool goodsCheck) public onlyActor(partyA.wallet) {
        require(currentState == State.Arrived, "Invalid state transition.");
        require(goodsCheck, "Goods check failed.");
        goodsCheckDate = block.timestamp;
        currentState = State.PaymentPending;
        emit CheckSuccess();
        emit StateTransition(State.Arrived, State.PaymentPending);
    }

    function makePayment() public onlyActor(partyA.wallet) {
        require(currentState == State.PaymentPending, "Invalid state transition.");
        require(block.timestamp <= arrivalDate + 15 days, "Payment time exceeded.");
        require(!paid, "Already paid.");
        
        paymentDate = block.timestamp;
        safeTransfer(payable(partyB.wallet), amount);
        paid = true;
        currentState = State.Completed;
        emit MakePayment();
        emit StateTransition(State.PaymentPending, State.Completed);
    }

    function latePayment() public onlyActor(partyA.wallet) {
        require(currentState == State.PaymentPending, "Invalid state transition.");
        require(block.timestamp <= arrivalDate + 29 days, "Late payment time exceeded.");
        require(!paid, "Already paid.");
        
        paymentDate = block.timestamp;
        safeTransfer(payable(partyB.wallet), amount + penaltyAmount);
        paid = true;
        currentState = State.Penalized;
        emit LatePayment();
        emit StateTransition(State.PaymentPending, State.Penalized);
    }

    function breachLatePayment() public onlyActor(partyA.wallet) {
        require(currentState == State.PaymentPending, "Invalid state transition.");
        require(block.timestamp > arrivalDate + 29 days, "Time for late payment breach not yet met.");
        require(!paid, "Already paid.");
        
        terminateDate = block.timestamp;
        currentState = State.Terminated;
        emit BreachLatePayment();
        emit StateTransition(State.PaymentPending, State.Terminated);
    }

    function safeTransfer(address payable to, uint256 value) internal {
        require(address(this).balance >= value, "Insufficient balance for transfer.");
        (bool success, ) = to.call{value: value}("");
        require(success, "Transfer failed.");
    }

    receive() external payable {}
}

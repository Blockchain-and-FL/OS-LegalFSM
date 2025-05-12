// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract LogisticsContract {
    enum State { drafted, active, goodsLoaded, inTransit, arrived, paymentPending, completed, penalized, violated, terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
    }

    Party public partyA;
    Party public partyB;

    uint256 public effectiveDate;
    uint256 public endDate;
    uint256 public activateDate;
    uint256 public expectedLoadingDate;
    uint256 public arrivalDate;
    uint256 public loadingDate;
    uint256 public departureDate;
    uint256 public violateDate;
    uint256 public goodsCheckDate;
    uint256 public paymentDate;
    uint256 public terminateDate;

    uint256 public amount;
    uint256 public penaltyAmount;
    bool public paid;

    event StateTransition(State from, State to);
    event activate_contract();
    event load_goods();
    event deliver_goods();
    event confirm_arrival();
    event breach_arrival();
    event check_fail();
    event check_pass();
    event make_payment();
    event pay_late();
    event breach_payment();

    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA = Party("Green Logistics Inc.", _partyAWallet);
        partyB = Party("FastTrack Shipping Co.", _partyBWallet);
        effectiveDate = 1730332800; // 2024-10-27
        endDate = 1732089600; // 2024-11-21
        expectedLoadingDate = 1730419200; // 2024-11-01
        amount = 8500 ether;
        penaltyAmount = amount / 10;
        paid = false;
        currentState = State.drafted;
    }

    function activateContract() public {
        require(currentState == State.drafted, "Invalid state transition.");
        require(block.timestamp >= effectiveDate && block.timestamp <= endDate, "Activation period invalid.");
        activateDate = block.timestamp;
        currentState = State.active;
        emit activate_contract();
        emit StateTransition(State.drafted, State.active);
    }

    function loadGoods() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < expectedLoadingDate, "Loading date passed.");
        loadingDate = block.timestamp;
        currentState = State.goodsLoaded;
        emit load_goods();
        emit StateTransition(State.active, State.goodsLoaded);
    }

    function deliverGoods() public {
        require(currentState == State.goodsLoaded, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        departureDate = block.timestamp;
        currentState = State.inTransit;
        emit deliver_goods();
        emit StateTransition(State.goodsLoaded, State.inTransit);
    }

    function confirmArrival() public {
        require(currentState == State.inTransit, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= loadingDate + 5 days, "Arrival confirmation period passed.");
        arrivalDate = block.timestamp;
        currentState = State.arrived;
        emit confirm_arrival();
        emit StateTransition(State.inTransit, State.arrived);
    }

    function breachArrival() public {
        require(currentState == State.inTransit, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > loadingDate + 5 days, "Breach period not reached.");
        violateDate = block.timestamp;
        currentState = State.violated;
        emit breach_arrival();
        emit StateTransition(State.inTransit, State.violated);
    }

    function checkFail(bool goodsCheck) public {
        require(currentState == State.arrived, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!goodsCheck, "Goods check passed.");
        terminateDate = block.timestamp;
        currentState = State.terminated;
        emit check_fail();
        emit StateTransition(State.arrived, State.terminated);
    }

    function checkPass(bool goodsCheck) public {
        require(currentState == State.arrived, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(goodsCheck, "Goods check failed.");
        goodsCheckDate = block.timestamp;
        currentState = State.paymentPending;
        emit check_pass();
        emit StateTransition(State.arrived, State.paymentPending);
    }

    function makePayment() public payable {
        require(currentState == State.paymentPending, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!paid, "Already paid.");
        require(block.timestamp <= arrivalDate + 15 days, "Payment period passed.");
        paid = true;
        paymentDate = block.timestamp;
        partyB.wallet.transfer(amount);
        currentState = State.completed;
        emit make_payment();
        emit StateTransition(State.paymentPending, State.completed);
    }

    function payLate() public payable {
        require(currentState == State.paymentPending, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!paid, "Already paid.");
        require(block.timestamp > arrivalDate + 15 days && block.timestamp < arrivalDate + 29 days, "Late payment period invalid.");
        paid = true;
        paymentDate = block.timestamp;
        partyB.wallet.transfer(amount + penaltyAmount);
        currentState = State.penalized;
        emit pay_late();
        emit StateTransition(State.paymentPending, State.penalized);
    }

    function breachPayment() public {
        require(currentState == State.paymentPending, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!paid, "Already paid.");
        require(block.timestamp > arrivalDate + 29 days, "Breach payment period not reached.");
        terminateDate = block.timestamp;
        currentState = State.terminated;
        emit breach_payment();
        emit StateTransition(State.paymentPending, State.terminated);
    }
}
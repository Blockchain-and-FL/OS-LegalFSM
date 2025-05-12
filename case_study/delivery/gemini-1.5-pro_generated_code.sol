//SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract LogisticsAgreement {

    enum State { drafted, active, goodsLoaded, inTransit, arrived, payment_pending, completed, penalized, violated, terminated }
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
    uint256 public amount;
    uint256 public penaltyAmount;
    uint256 public expectedLoadingDate;
    uint256 public loadingDate;
    uint256 public departureDate;
    uint256 public arrivalDate;
    uint256 public violateDate;
    uint256 public terminateDate;
    uint256 public goodsCheckDate;
    uint256 public paymentDate;

    bool public paid;
    bool public locked = false;



    constructor(address payable _partyA, address payable _partyB) {
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
        partyA.name = "Green Logistics Inc.";
        partyB.name = "FastTrack Shipping Co.";
        effectiveDate = 1729958400; // 2024-10-27 Unix Timestamp
        endDate = 1732118400; // 2024-11-21 Unix Timestamp
        expectedLoadingDate = 1730390400; // 2024-11-01 Unix Timestamp
        paid = false;
        amount = 8500 * 10**18; // $8500 in wei
        penaltyAmount = amount / 10;
        currentState = State.drafted;
    }


    // Helper function
    function transferTo(address payable recipient, uint256 _amount) internal {
        require(address(this).balance >= _amount, "Insufficient balance.");
        (bool success, ) = recipient.call{value: _amount}("");
        require(success, "Transfer failed.");
    }


    event StateTransition(State from, State to);
    event activate_contract();
    event load_goods();
    event deliver_goods();
    event confirm_arrival();
    event breach_arrival();
    event check_fail();
    event check_pass();
    event make_payment();
    event late_pay();
    event breach_payment();




    function activateContract() public {
        require(currentState == State.drafted, "Invalid state transition.");
        require(block.timestamp >= effectiveDate && block.timestamp <= endDate, "Contract activation time passed.");
        activateDate = block.timestamp;
        currentState = State.active;
        emit activate_contract();
        emit StateTransition(State.drafted, State.active);
    }

    function loadGoods() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp <= expectedLoadingDate, "Loading date passed.");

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
        require(block.timestamp <= loadingDate + 5 days, "Arrival time passed.");

        arrivalDate = block.timestamp;
        currentState = State.arrived;

        emit confirm_arrival();
        emit StateTransition(State.inTransit, State.arrived);
    }

    function breachArrivalTime() public {
        require(currentState == State.inTransit, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > loadingDate + 5 days, "Arrival time not passed yet.");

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

    function checkSuccess(bool goodsCheck) public {
        require(currentState == State.arrived, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(goodsCheck, "Goods check not passed.");

        goodsCheckDate = block.timestamp;
        currentState = State.payment_pending;


        emit check_pass();
        emit StateTransition(State.arrived, State.payment_pending);

    }

    function makePayment() public payable {
        require(currentState == State.payment_pending, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp <= arrivalDate + 15 days, "Payment time passed.");

        paid = true;
        paymentDate = block.timestamp;
        transferTo(partyB.wallet, amount);
        currentState = State.completed;


        emit make_payment();
        emit StateTransition(State.payment_pending, State.completed);
    }

    function latePay() public payable {
        require(currentState == State.payment_pending, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!paid, "Already paid.");
        require(block.timestamp <= arrivalDate + 29 days && block.timestamp> arrivalDate+15 days, "Payment time passed.");

        paid = true;
        paymentDate = block.timestamp;
        transferTo(partyB.wallet, amount + penaltyAmount);
        currentState = State.penalized;

        emit late_pay();
        emit StateTransition(State.payment_pending, State.penalized);


    }

    function breachLatePayment() public {
        require(currentState == State.payment_pending, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!paid, "Already paid.");
        require(block.timestamp > arrivalDate + 29 days, "Payment time not passed");

        terminateDate = block.timestamp;
        currentState = State.terminated;

        emit breach_payment();
        emit StateTransition(State.payment_pending, State.terminated);

    }

}
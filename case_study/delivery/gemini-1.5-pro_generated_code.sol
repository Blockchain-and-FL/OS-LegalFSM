//SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract LogisticsAgreement {

    enum State { draft, active, goodsLoaded, inTransit, arrived, payment_pending, completed, penalized, violated, terminated }
    State public currentState;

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
        effectiveDate = timestampFromString("2024-10-27");
        endDate = timestampFromString("2024-11-21");
        expectedLoadingDate = timestampFromString("2024-11-01");
        amount = 8500 * 10**18; // $8500 in wei
        penaltyAmount = amount / 10;
        currentState = State.draft;
    }


    function timestampFromString(string memory _dateString) internal pure returns (uint256) {
        bytes memory _bytes = bytes(_dateString);
        uint256 _year = uint256(uint8(_bytes[0]) - 48) * 1000 + uint256(uint8(_bytes[1]) - 48) * 100 + uint256(uint8(_bytes[2]) - 48) * 10 + uint256(uint8(_bytes[3]) - 48);
        uint256 _month = uint256(uint8(_bytes[5]) - 48) * 10 + uint256(uint8(_bytes[6]) - 48);
        uint256 _day = uint256(uint8(_bytes[8]) - 48) * 10 + uint256(uint8(_bytes[9]) - 48);
        return ( _year * 31536000) + (_month*2592000) + (_day * 86400); // Not precise but sufficient for demo
    }




    modifier nonReentrant() {
        require(!locked, "Reentrancy prevented");
        locked = true;
        _;
        locked = false;
    }

     function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }


    event StateTransition(State from, State to);
    event sign_agreement();
    event load_goods();
    event deliver_goods();
    event confirm_arrival();
    event breach_arrival_time();
    event check_fail();
    event check_success();
    event make_payment();
    event late_payment();
    event breach_late_payment();




    function signAgreement() public nonReentrant {
        require(currentState == State.draft, "Invalid state transition.");
        Party storage actor = (msg.sender == partyA.wallet) ? partyA : partyB;
        require(!actor.signed, "Already signed.");
        actor.signed=true;

        if (block.timestamp >= effectiveDate && block.timestamp <= endDate && partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            currentState = State.active;

             emit StateTransition(State.draft, State.active);
        }
           emit sign_agreement();
    }

    function loadGoods() public nonReentrant {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp <= expectedLoadingDate, "Loading date passed.");

        loadingDate = block.timestamp;
        currentState = State.goodsLoaded;


         emit load_goods();
         emit StateTransition(State.active, State.goodsLoaded);
    }

    function deliverGoods() public nonReentrant {
        require(currentState == State.goodsLoaded, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        departureDate = block.timestamp;
        currentState = State.inTransit;

          emit deliver_goods();
          emit StateTransition(State.goodsLoaded, State.inTransit);

    }

    function confirmArrival() public nonReentrant {
        require(currentState == State.inTransit, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= loadingDate + 5 days, "Arrival time passed.");

        arrivalDate = block.timestamp;
        currentState = State.arrived;

           emit confirm_arrival();
           emit StateTransition(State.inTransit, State.arrived);
    }

    function breachArrivalTime() public nonReentrant {
        require(currentState == State.inTransit, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > loadingDate + 5 days, "Arrival time not passed yet.");

        violateDate = block.timestamp;
        currentState = State.violated;

            emit breach_arrival_time();
           emit StateTransition(State.inTransit, State.violated);
    }

    function checkFail(bool goodsCheck) public nonReentrant {
        require(currentState == State.arrived, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!goodsCheck, "Goods check passed.");

        terminateDate = block.timestamp;
        currentState = State.terminated;

          emit check_fail();
          emit StateTransition(State.arrived, State.terminated);
    }

    function checkSuccess(bool goodsCheck) public nonReentrant {
        require(currentState == State.arrived, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(goodsCheck, "Goods check not passed.");

        goodsCheckDate = block.timestamp;
        currentState = State.payment_pending;


        emit check_success();
        emit StateTransition(State.arrived, State.payment_pending);

    }

    function makePayment() public nonReentrant {
        require(currentState == State.payment_pending, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp <= arrivalDate + 15 days, "Payment time passed.");

        paid = true;
        paymentDate = block.timestamp;
         safeTransfer(partyB.wallet, amount);
        currentState = State.completed;


          emit make_payment();
         emit StateTransition(State.payment_pending, State.completed);
    }

    function latePayment() public nonReentrant {
        require(currentState == State.payment_pending, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!paid, "Already paid.");
        require(block.timestamp <= arrivalDate + 29 days && block.timestamp> arrivalDate+15 days, "Payment time passed.");

        paid = true;
        paymentDate = block.timestamp;
        safeTransfer(partyB.wallet, amount + penaltyAmount);
        currentState = State.penalized;

          emit late_payment();
        emit StateTransition(State.payment_pending, State.penalized);


    }

    function breachLatePayment() public nonReentrant{
        require(currentState == State.payment_pending, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!paid, "Already paid.");
        require(block.timestamp > arrivalDate + 29 days, "Payment time not passed");

        terminateDate = block.timestamp;
        currentState = State.terminated;

        emit breach_late_payment();
        emit StateTransition(State.payment_pending, State.terminated);

    }



}
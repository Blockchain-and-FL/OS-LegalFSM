pragma solidity ^0.8.0;

contract LogisticsContract {
    enum State { draft, active, goodsLoaded, inTransit, arrived, payment_pending, penalized, completed, terminated, violated }

    address public partyA;
    address public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint public effectiveDate;
    uint public endDate;
    uint public executionDate;
    uint public amount;
    uint public penaltyAmount;
    uint public expectedLoadingDate;
    bool public paid;
    uint public loadingDate;
    uint public departureDate;
    uint public arrivalDate;
    uint public violateDate;
    uint public terminateDate;
    uint public goodsCheckDate;
    uint public paymentDate;

    event sign_agreement(address indexed actor);
    event load_goods();
    event deliver_goods();
    event confirm_arrival();
    event breach_arrival_time();
    event check_fail();
    event check_success();
    event make_payment();
    event late_payment();
    event breach_late_payment();
    event StateTransition(State from, State to);

    constructor() {
        partyAName = "Green Logistics Inc.";
        partyBName = "FastTrack Shipping Co.";
        partyASigned = false;
        partyBSigned = false;
        effectiveDate = uint(keccak256(abi.encodePacked("2024-10-27"))) * 1 seconds;
        endDate = uint(keccak256(abi.encodePacked("2024-11-21"))) * 1 seconds;
        executionDate = 0;
        amount = 8500 * 1 ether;
        penaltyAmount = amount * 10 / 100;
        expectedLoadingDate = uint(keccak256(abi.encodePacked("2024-11-01"))) * 1 seconds;
        paid = false;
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
        if (partyASigned && partyBSigned && block.timestamp >= effectiveDate && block.timestamp <= endDate) {
            executionDate = block.timestamp;
        }
        currentState = State.active;
        emit sign_agreement(msg.sender);
        emit StateTransition(State.draft, State.active);
    }

    function loadGoods() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp <= expectedLoadingDate, "Loading time passed.");
        loadingDate = block.timestamp;
        currentState = State.goodsLoaded;
        emit load_goods();
        emit StateTransition(State.active, State.goodsLoaded);
    }

    function deliverGoods() public {
        require(currentState == State.goodsLoaded, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        departureDate = block.timestamp;
        currentState = State.inTransit;
        emit deliver_goods();
        emit StateTransition(State.goodsLoaded, State.inTransit);
    }

    function confirmArrival() public {
        require(currentState == State.inTransit, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= loadingDate + 5 days, "Arrival time passed.");
        arrivalDate = block.timestamp;
        currentState = State.arrived;
        emit confirm_arrival();
        emit StateTransition(State.inTransit, State.arrived);
    }

    function breachArrivalTime() public {
        require(currentState == State.inTransit, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > loadingDate + 5 days, "Arrival time not passed.");
        violateDate = block.timestamp;
        currentState = State.violated;
        emit breach_arrival_time();
        emit StateTransition(State.inTransit, State.violated);
    }

    function checkFail(bool goodsCheck) public {
        require(currentState == State.arrived, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(!goodsCheck, "Goods check result is true.");
        terminateDate = block.timestamp;
        currentState = State.terminated;
        emit check_fail();
        emit StateTransition(State.arrived, State.terminated);
    }

    function checkSuccess(bool goodsCheck) public {
        require(currentState == State.arrived, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(goodsCheck, "Goods check result is false.");
        goodsCheckDate = block.timestamp;
        currentState = State.payment_pending;
        emit check_success();
        emit StateTransition(State.arrived, State.payment_pending);
    }

    function makePayment(bool checkResult) public {
        require(currentState == State.payment_pending, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(checkResult, "Check result is false.");
        require(block.timestamp <= arrivalDate + 15 days, "Payment time passed.");
        paid = true;
        paymentDate = block.timestamp;
        safeTransfer(payable(partyB), amount);
        currentState = State.completed;
        emit make_payment();
        emit StateTransition(State.payment_pending, State.completed);
    }

    function latePayment() public {
        require(currentState == State.payment_pending, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(!paid && block.timestamp <= arrivalDate + 29 days, "Late payment time passed.");
        paymentDate = block.timestamp;
        safeTransfer(payable(partyB), amount + penaltyAmount);
        currentState = State.penalized;
        emit late_payment();
        emit StateTransition(State.payment_pending, State.penalized);
    }

    function breachLatePayment() public {
        require(currentState == State.payment_pending, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(!paid && block.timestamp > arrivalDate + 29 days, "Late payment time not passed.");
        terminateDate = block.timestamp;
        currentState = State.terminated;
        emit breach_late_payment();
        emit StateTransition(State.payment_pending, State.terminated);
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        recipient.transfer(amount);
    }
}

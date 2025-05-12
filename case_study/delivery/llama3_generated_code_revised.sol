pragma solidity ^0.8.0;

contract LogisticsContract {
    enum State { drafted, active, goodsLoaded, inTransit, arrived, paymentPending, penalized, completed, violated, terminated }
    State public currentState;

    address payable public partyA;
    address payable public partyB;
    string public partyAName;
    string public partyBName;
    uint public effectiveDate;
    uint public endDate;
    uint public activateDate;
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

    event ActivateContract();
    event LoadGoods();
    event DeliverGoods();
    event ConfirmArrival();
    event BreachArrival();
    event CheckFail();
    event CheckPass();
    event MakePayment();
    event PayLate();
    event BreachPayment();
    event StateTransition(State, State);

    constructor(string memory _partyAName, string memory _partyBName, uint _effectiveDate, uint _endDate, uint _amount, uint _penaltyAmount, uint _expectedLoadingDate) public {
        partyA = payable(address(this));
        partyB = payable(address(this));
        partyAName=_partyAName;
        partyBName=_partyBName;
        effectiveDate = _effectiveDate;
        endDate = _endDate;
        amount = _amount;
        penaltyAmount = (_amount * 10) / 100;
        expectedLoadingDate = _expectedLoadingDate;
        paid = false;
        currentState = State.drafted;
    }

    function activateContract() public {
        require(currentState == State.drafted, "Invalid state transition.");
        require(block.timestamp >= effectiveDate && block.timestamp <= endDate, "Contract not active.");
        activateDate = block.timestamp;
        currentState = State.active;
        emit ActivateContract();
        emit StateTransition(State.drafted, State.active);
    }

    function loadGoods() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= expectedLoadingDate, "Loading deadline passed.");
        loadingDate = block.timestamp;
        currentState = State.goodsLoaded;
        emit LoadGoods();
        emit StateTransition(State.active, State.goodsLoaded);
    }

    function deliverGoods() public {
        require(currentState == State.goodsLoaded, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        departureDate = block.timestamp;
        currentState = State.inTransit;
        emit DeliverGoods();
        emit StateTransition(State.goodsLoaded, State.inTransit);
    }

    function confirmArrival() public {
        require(currentState == State.inTransit, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= loadingDate && block.timestamp <= loadingDate + 5 days, "Arrival time passed.");
        arrivalDate = block.timestamp;
        currentState = State.arrived;
        emit ConfirmArrival();
        emit StateTransition(State.inTransit, State.arrived);
    }

    function breachArrival() public {
        require(currentState == State.inTransit, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > loadingDate + 5 days, "Arrival deadline passed.");
        violateDate = block.timestamp;
        currentState = State.violated;
        emit BreachArrival();
        emit StateTransition(State.inTransit, State.violated);
    }

    function checkFail(bool goodsCheck) public {
        require(currentState == State.arrived, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(!goodsCheck, "Goods check passed.");
        terminateDate = block.timestamp;
        currentState = State.terminated;
        emit CheckFail();
        emit StateTransition(State.arrived, State.terminated);
    }

    function checkPass(bool goodsCheck) public {
        require(currentState == State.arrived, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(goodsCheck, "Goods check failed.");
        goodsCheckDate = block.timestamp;
        currentState = State.paymentPending;
        emit CheckPass();
        emit StateTransition(State.arrived, State.paymentPending);
    }

    function makePayment() public payable {
        require(currentState == State.paymentPending, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(!paid, "Payment already made.");
        require(block.timestamp >= arrivalDate && block.timestamp <= arrivalDate + 15 days, "Payment time passed.");
        paid = true;
        paymentDate = block.timestamp;
        transferTo(partyB, amount);
        currentState = State.completed;
        emit MakePayment();
        emit StateTransition(State.paymentPending, State.completed);
    }

    function payLate() public payable {
        require(currentState == State.paymentPending, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(!paid, "Payment already made.");
        require(block.timestamp > arrivalDate + 15 days && block.timestamp <= arrivalDate + 29 days, "Payment deadline passed.");
        paid = true;
        paymentDate = block.timestamp;
        transferTo(partyB, amount + penaltyAmount);
        currentState = State.penalized;
        emit PayLate();
        emit StateTransition(State.paymentPending, State.penalized);
    }

    function breachPayment() public {
        require(currentState == State.paymentPending, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(!paid, "Payment already made.");
        require(block.timestamp > arrivalDate + 29 days, "Payment deadline passed.");
        terminateDate = block.timestamp;
        currentState = State.terminated;
        emit BreachPayment();
        emit StateTransition(State.paymentPending, State.terminated);
    }

    function transferTo(address payable recipient, uint amount) internal {
        recipient.transfer(amount);
    }
}

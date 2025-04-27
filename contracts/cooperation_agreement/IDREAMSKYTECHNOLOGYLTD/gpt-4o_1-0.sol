// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Expired, Terminated, Violated }
    State public currentState = State.Draft;

    struct Party {
        string name;
        address wallet;
        bool signed;
        bool notifyChange;
        bool exitGracePeriodStatus;
        uint256 revenue;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public effectivePeriod = 365 days;
    bool public isRenewed = false;
    uint256 public renewPeriod = 365 days;

    uint256 public terminationNoticePeriod = 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated = false;
    string public violationDetails;
    uint256 public violationDate;
    bool public competitorAdvertisement = false;
    uint256 public performanceBond = 0;
    uint256 public violationCount = 0;
    uint256 public totalRevenue = 0;
    uint256 public badDebtRate = 0;
    uint256 public feeCollectionRate = 0;
    uint256 public loss = 0;
    bool public transferRequest = false;
    bool public transferApproval = false;

    event StateTransition(State from, State to);
    event SignAgreement();
    event ContractRenewalCheck();
    event BreachAdvertisement();
    event BusinessChangeNotification();
    event TransferContract();
    event RevenueSettlement();
    event BreachContract();

    constructor(address partyAAddress, address partyBAddress) {
        partyA = Party("Dazzle Interactive Network Technologies Co., Ltd.", partyAAddress, false, false, false, 0);
        partyB = Party("Shenzhen iDreamSky Technology Co., Ltd.", partyBAddress, false, false, false, 0);
    }

    modifier onlyInState(State state) {
        require(currentState == state, "Invalid state.");
        _;
    }

    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Unauthorized: Not Party A.");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized: Not Party B.");
        _;
    }

    function signAgreement() public onlyInState(State.Draft) {
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit SignAgreement();
    }

    function contractRenewalCheck(bool renewDecision) public onlyInState(State.Active) {
        require(block.timestamp <= endDate && !isTerminated && !isRenewed, "Renewal not applicable.");
        if (renewDecision) {
            isRenewed = true;
            endDate += renewPeriod;
        } else {
            currentState = State.Expired;
            terminationDate = block.timestamp;
            isTerminated = true;
            emit StateTransition(State.Active, State.Expired);
        }
        emit ContractRenewalCheck();
    }

    function breachAdvertisement(bool advertisementOccurred) public onlyInState(State.Active) {
        require(advertisementOccurred, "Advertisement not breached.");
        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        currentState = State.Violated;
        emit StateTransition(State.Active, State.Violated);
        emit BreachAdvertisement();
    }

    function businessChangeNotification(bool businessChange) public onlyInState(State.Active) onlyPartyB {
        require(businessChange, "No business change.");
        partyB.notifyChange = true;
        partyB.exitGracePeriodStatus = true;
        emit BusinessChangeNotification();
    }

    function transferContract(bool transferRequestFlag, bool transferApprovalFlag, uint256 lossAmount) public onlyInState(State.Active) onlyPartyB {
        require(transferRequestFlag && !transferApprovalFlag, "Invalid transfer request.");
        violationDate = block.timestamp;
        violationDetails = "Transfer without Party A's consent";
        isTerminated = true;
        payable(partyA.wallet).transfer(lossAmount);
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
        emit TransferContract();
    }

    function revenueSettlement(uint256 revenue, uint256 badDebt, uint256 feeCollectionRateValue) public onlyInState(State.Active) onlyPartyA {
        require(revenue > 0, "Revenue must be greater than zero.");
        if (feeCollectionRateValue > 15) {
            feeCollectionRateValue = 15;
        }
        uint256 netRevenue = revenue * (100 - badDebt - feeCollectionRateValue) / 100;
        partyB.revenue = netRevenue * 70 / 100;
        partyA.revenue = netRevenue * 30 / 100;
        emit RevenueSettlement();
    }

    function breachContract(bool violationOccurred) public onlyInState(State.Active) onlyPartyB {
        require(violationOccurred, "No violation occurred.");
        violationDetails = "Contract breach";
        performanceBond += 5000;
        violationCount += 1;
        if (violationCount >= 3) {
            isTerminated = true;
            terminationDate = block.timestamp;
            payable(partyA.wallet).transfer(performanceBond);
            currentState = State.Terminated;
            emit StateTransition(State.Active, State.Terminated);
        }
        emit BreachContract();
    }
}

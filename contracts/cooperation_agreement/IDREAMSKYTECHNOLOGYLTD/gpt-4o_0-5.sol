// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { Draft, Active, Expired, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
        uint revenue;
    }

    Party public partyA;
    Party public partyB;

    uint public executionDate;
    uint public endDate;
    uint public effectivePeriod = 365 days;
    bool public isRenewed;
    uint public renewPeriod = 365 days;
    uint public terminationNoticePeriod = 30 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    string public violationDetails;
    uint public violationDate;
    bool public competitorAdvertisement;
    bool public transferRequest;
    bool public transferApproval;
    uint public performanceBond;
    uint public violationCount;
    uint public totalRevenue;
    uint public badDebtRate;
    uint public feeCollectionRate;
    uint public loss;
    bool public partyB_exitGracePeriodStatus;
    bool public partyB_notifyChange;

    event StateTransition(State from, State to);
    event SignAgreement();
    event ContractRenewalCheck();
    event BreachAdvertisement();
    event BusinessChangeNotification();
    event TransferContract();
    event RevenueSettlement();
    event BreachContract();

    modifier onlyParty(address sender) {
        require(sender == partyA.wallet || sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor(address payable _partyA, address payable _partyB) {
        partyA = Party("Dazzle Interactive Network Technologies Co., Ltd.", _partyA, false, 0);
        partyB = Party("Shenzhen iDreamSky Technology Co., Ltd.", _partyB, false, 0);
        currentState = State.Draft;
    }

    function signAgreement() public onlyParty(msg.sender) {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit SignAgreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck(bool renew_decision) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < endDate && !isTerminated && !isRenewed, "Renewal conditions not met.");
        if (renew_decision) {
            isRenewed = true;
            endDate += renewPeriod;
            emit ContractRenewalCheck();
        } else {
            currentState = State.Expired;
            terminationDate = block.timestamp;
            isTerminated = true;
            emit ContractRenewalCheck();
            emit StateTransition(State.Active, State.Expired);
        }
    }

    function breachAdvertisement(bool competitorAdvertisement) public onlyParty(msg.sender) {
        require(currentState == State.Active, "Invalid state transition.");
        require(competitorAdvertisement, "No competitor advertisement breach.");
        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        currentState = State.Violated;
        emit BreachAdvertisement();
        emit StateTransition(State.Active, State.Violated);
    }

    function businessChangeNotification(bool businessChange) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(businessChange, "No business change notification.");
        partyB_notifyChange = true;
        partyB_exitGracePeriodStatus = true;
        emit BusinessChangeNotification();
    }

    function transferContract(bool transferRequest, bool transferApproval, uint loss) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(transferRequest && !transferApproval, "Transfer conditions not met.");
        violationDate = block.timestamp;
        violationDetails = "Transfer without Party A's consent";
        isTerminated = true;
        partyA.wallet.transfer(loss);
        currentState = State.Terminated;
        emit TransferContract();
        emit StateTransition(State.Active, State.Terminated);
    }

    function revenueSettlement(uint totalRevenue, uint badDebtRate, uint feeCollectionRate) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(totalRevenue > 0, "Total revenue must be greater than zero.");
        if (feeCollectionRate > 15) {
            feeCollectionRate = 15;
        }
        partyB.revenue = totalRevenue * (100 - badDebtRate - feeCollectionRate) * 70 / 10000;
        partyA.revenue = totalRevenue * (100 - badDebtRate - feeCollectionRate) * 30 / 10000;
        emit RevenueSettlement();
    }

    function breachContract(bool violationOccurred) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(violationOccurred, "No contract breach occurred.");
        violationDetails = "Contract breach";
        performanceBond += 5000;
        violationCount += 1;
        if (violationCount >= 3) {
            isTerminated = true;
            terminationDate = block.timestamp;
            partyA.wallet.transfer(performanceBond);
            currentState = State.Terminated;
            emit BreachContract();
            emit StateTransition(State.Active, State.Terminated);
        }
    }
}
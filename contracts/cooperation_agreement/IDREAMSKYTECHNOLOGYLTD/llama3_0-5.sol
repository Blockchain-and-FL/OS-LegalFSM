pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, expired, terminated, violated, completed }

    address public partyA;
    address public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint public executionDate;
    uint public endDate;
    bool public isRenewed;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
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
    bool public partyBExitGracePeriodStatus;
    bool public partyBNotifyChange;

    constructor() {
        partyAName = "Dazzle Interactive Network Technologies Co., Ltd.";
        partyBName = "Shenzhen iDreamSky Technology Co., Ltd.";
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        endDate = 0;
        isRenewed = false;
        renewPeriod = 365 days;
        terminationNoticePeriod = 30 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        isTerminated = false;
        violationDetails = "";
        violationDate = 0;
        competitorAdvertisement = false;
        transferRequest = false;
        transferApproval = false;
        performanceBond = 0;
        violationCount = 0;
        totalRevenue = 0;
        badDebtRate = 0;
        feeCollectionRate = 0;
        loss = 0;
        partyBExitGracePeriodStatus = false;
        partyBNotifyChange = false;
        currentState = State.draft;
    }

    event SignAgreement(address party);
    event ContractRenewalCheck(bool renewDecision);
    event BreachAdvertisement();
    event BusinessChangeNotification();
    event TransferContract();
    event RevenueSettlement();
    event BreachContract();
    event StateTransition(State prevState, State nextState);

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit SignAgreement(msg.sender);
            emit StateTransition(State.draft, State.active);
        }
    }

    function contractRenewalCheck(bool renewDecision) public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate, "Contract has already expired.");
        require(!isTerminated, "Contract has already been terminated.");
        require(!isRenewed, "Contract has already been renewed.");
        if (renewDecision) {
            isRenewed = true;
            endDate += renewPeriod;
            emit ContractRenewalCheck(renewDecision);
        } else {
            currentState = State.expired;
            terminationDate = block.timestamp;
            isTerminated = true;
            emit StateTransition(State.active, State.expired);
        }
    }

    function breachAdvertisement(bool competitorAdvertisement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(competitorAdvertisement, "Competitor advertisement is false.");
        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        currentState = State.violated;
        emit BreachAdvertisement();
        emit StateTransition(State.active, State.violated);
    }

    function businessChangeNotification(bool businessChange) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(businessChange, "Business change is false.");
        partyBNotifyChange = true;
        partyBExitGracePeriodStatus = true;
        emit BusinessChangeNotification();
    }

    function transferContract(bool transferRequest, bool transferApproval, uint loss) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(transferRequest && !transferApproval, "Invalid transfer request.");
        violationDate = block.timestamp;
        violationDetails = "Transfer without Party A's consent";
        isTerminated = true;
        safeTransfer(payable(partyA), loss);
        emit TransferContract();
        emit StateTransition(State.active, State.terminated);
    }

    function revenueSettlement(uint totalRevenue, uint badDebtRate, uint feeCollectionRate) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(totalRevenue > 0, "Total revenue is zero.");
        if (feeCollectionRate > 15) {
            feeCollectionRate = 15;
        }
        uint partyBRevenue = totalRevenue * (1 - badDebtRate - feeCollectionRate) * 70 / 100;
        uint partyARevenue = totalRevenue * (1 - badDebtRate - feeCollectionRate) * 30 / 100;
        // Update partyA and partyB revenue
        emit RevenueSettlement();
    }

    function breachContract(bool violationOccurred) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(violationOccurred, "Violation is false.");
        violationDetails = "Contract breach";
        performanceBond += 5000;
        violationCount++;
        if (violationCount >= 3) {
            isTerminated = true;
            terminationDate = block.timestamp;
            safeTransfer(payable(partyA), performanceBond);
            currentState = State.terminated;
            emit BreachContract();
            emit StateTransition(State.active, State.terminated);
        } else {
            currentState = State.violated;
            emit BreachContract();
            emit StateTransition(State.active, State.violated);
        }
    }
}

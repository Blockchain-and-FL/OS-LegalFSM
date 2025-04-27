pragma solidity ^0.8.0;

contract Agreement {
    // State enumeration
    enum State { draft, active, expired, terminated, violated, completed }

    // State variables
    State public currentState;
    bool public partyA_signed;
    bool public partyB_signed;
    uint public executionDate;
    uint public endDate;
    bool public isRenewed;
    uint public renewPeriod;
    bool public isTerminated;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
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

    // Address variables
    address payable public partyA;
    address payable public partyB;

    // Events
    event sign_agreement();
    event contract_renewal_check(bool renew_decision);
    event breach_advertisement();
    event business_change_notification();
    event transfer_contract();
    event revenue_settlement();
    event breach_contract();
    event StateTransition(State from, State to);

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Unauthorized party.");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Unauthorized party.");
        _;
    }

    // Constructor
    constructor() {
        partyA = payable(address("0x...")); // replace with partyA's wallet address
        partyB = payable(address("0x...")); // replace with partyB's wallet address
        currentState = State.draft;
        partyA_signed = false;
        partyB_signed = false;
        executionDate = 0;
        endDate = 0;
        isRenewed = false;
        renewPeriod = 365 days;
        isTerminated = false;
        terminationNoticePeriod = 30 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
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
        partyB_exitGracePeriodStatus = false;
        partyB_notifyChange = false;
    }

    // FSM transitions
    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA) {
            partyA_signed = true;
        } else if (msg.sender == partyB) {
            partyB_signed = true;
        }
        if (partyA_signed && partyB_signed) {
            executionDate = block.timestamp;
            endDate = executionDate + renewPeriod;
            currentState = State.active;
            emit sign_agreement();
            emit StateTransition(State.draft, State.active);
        }
    }

    function contractRenewalCheck(bool renew_decision) public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate, "Contract has already expired.");
        require(!isTerminated, "Contract has already been terminated.");
        require(!isRenewed, "Contract has already been renewed.");
        if (renew_decision) {
            isRenewed = true;
            endDate += renewPeriod;
        } else {
            currentState = State.expired;
            terminationDate = block.timestamp;
            isTerminated = true;
        }
        emit contract_renewal_check(renew_decision);
        emit StateTransition(State.active, currentState);
    }

    function breachAdvertisement(bool competitorAdvertisement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(competitorAdvertisement, "Advertising on competing platform is false.");
        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        currentState = State.violated;
        emit breach_advertisement();
        emit StateTransition(State.active, State.violated);
    }

    function businessChangeNotification(bool businessChange) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(businessChange, "Business change notification is false.");
        partyB_notifyChange = true;
        partyB_exitGracePeriodStatus = true;
        emit business_change_notification();
    }

    function transferContract(bool transferRequest, bool transferApproval, uint loss) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(transferRequest, "Transfer request is false.");
        require(!transferApproval, "Transfer approval is true.");
        violationDate = block.timestamp;
        violationDetails = "Transfer without Party A's consent";
        isTerminated = true;
        partyB.transfer(loss);
        emit transfer_contract();
        emit StateTransition(State.active, State.terminated);
    }

    function revenueSettlement(uint totalRevenue, uint badDebtRate, uint feeCollectionRate) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(totalRevenue > 0, "Total revenue is zero.");
        if (feeCollectionRate > 15) {
            feeCollectionRate = 15;
        }
        uint partyBRevenue = totalRevenue * (1 - badDebtRate - feeCollectionRate) * 70 / 100;
        uint partyARevenue = totalRevenue * (1 - badDebtRate - feeCollectionRate) * 30 / 100;
        // Update partyA and partyB revenue variables
        emit revenue_settlement();
    }

    function breachContract(bool violationOccurred) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(violationOccurred, "Contract breach is false.");
        violationDetails = "Contract breach";
        performanceBond += 5000;
        violationCount++;
        if (violationCount >= 3) {
            isTerminated = true;
            terminationDate = block.timestamp;
            partyA.transfer(performanceBond);
        }
        emit breach_contract();
        emit StateTransition(State.active, currentState);
    }
}

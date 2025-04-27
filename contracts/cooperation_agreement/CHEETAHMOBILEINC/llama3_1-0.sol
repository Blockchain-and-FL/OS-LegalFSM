pragma solidity ^0.8.0;

contract Agreement {

    // State enum
    enum State { draft, active, terminated, violated, completed }

    // State variables
    State public currentState;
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
    uint public defaultTraffic;
    uint public nonDefaultTraffic;
    uint public partyArevenueShare;
    uint public revenueShareDefault;
    uint public revenueShareNonDefault;
    bool public isTerminated;
    bool public isViolated;
    string public violationDetails;
    uint public violationDate;
    uint public threshold;

    // Events
    event sign_agreement();
    event renew_decision(bool renewed);
    event breach_contract_notice();
    event breach_contract();
    event revenue_share_calculation();
    event misuse_information();
    event transfer_violation();
    event StateTransition(State prevState, State nextState);

    // Modifiers
    modifier onlyPartyA {
        require(msg.sender == partyA, "Unauthorized party.");
        _;
    }

    modifier onlyPartyB {
        require(msg.sender == partyB, "Unauthorized party.");
        _;
    }

    // Constructor
    constructor() {
        partyAName = "Beike Internet Security Technology Co., Ltd.";
        partyBName = "Baidu Online Network Technology (Beijing) Co., Ltd.";
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        endDate = 0;
        isRenewed = false;
        renewPeriod = 12 * 30 days;
        terminationNoticePeriod = 30 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        defaultTraffic = 0;
        nonDefaultTraffic = 0;
        partyArevenueShare = 0;
        revenueShareDefault = 0;
        revenueShareNonDefault = 0;
        isTerminated = false;
        isViolated = false;
        violationDetails = "";
        violationDate = 0;
        threshold = 50000;
        currentState = State.draft;
    }

    // FSM implementations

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
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function renewDecision(bool bothRenewDecision) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= endDate - 30 days, "Renewal time passed.");
        require(!isTerminated, "Contract is already terminated.");
        if (bothRenewDecision) {
            isRenewed = true;
            endDate += renewPeriod;
        } else {
            terminationDate = block.timestamp;
            isTerminated = true;
            currentState = State.terminated;
            emit StateTransition(State.active, State.terminated);
        }
        emit renew_decision(bothRenewDecision);
    }

    function breachContractNotice(uint revenueShare) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        partyArevenueShare = revenueShare;
        emit breach_contract_notice();
    }

    function breachContract() public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(partyBbreach, "Party B has not breached the contract.");
        violationDate = block.timestamp;
        isViolated = true;
        uint amount = (partyArevenueShare * 30) / 100;
        safeTransfer(payable(partyA), amount);
        currentState = State.violated;
        emit breach_contract();
        emit StateTransition(State.active, State.violated);
    }

    function revenueShareCalculation(uint defaultTraffic, uint nonDefaultTraffic) public {
        require(currentState == State.active, "Invalid state transition.");
        if (defaultTraffic < threshold) {
            revenueShareDefault = 5;
            revenueShareNonDefault = 8;
        } else {
            revenueShareDefault = 10;
            revenueShareNonDefault = 16;
        }
        emit revenue_share_calculation();
    }

    function misuseInformation(bool commercialUse) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(commercialUse, "Not a commercial use.");
        violationDate = block.timestamp;
        violationDetails = "Commercial use of Party B's information";
        isViolated = true;
        currentState = State.violated;
        emit misuse_information();
        emit StateTransition(State.active, State.violated);
    }

    function transferViolation(bool thirdPartyTransfer) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(thirdPartyTransfer, "Not a transfer violation.");
        violationDate = block.timestamp;
        violationDetails = "Transfer of rights to third party";
        isViolated = true;
        currentState = State.violated;
        emit transfer_violation();
        emit StateTransition(State.active, State.violated);
    }

    // Utility function
    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }
}

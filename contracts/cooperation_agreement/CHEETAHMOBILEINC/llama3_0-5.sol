pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated, completed }
    State public currentState;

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

    uint public defaultTraffic;
    uint public nonDefaultTraffic;
    uint public partyARevenueShare;
    uint public revenueShareDefault;
    uint public revenueShareNonDefault;

    bool public isTerminated;
    bool public isViolated;
    string public violationDetails;
    uint public violationDate;

    uint public threshold;

    event sign_agreement();
    event renew_decision(bool bothRenewDecision);
    event breach_contract_notice(uint revenueShare);
    event breach_contract();
    event revenue_share_calculation(uint defaultTraffic, uint nonDefaultTraffic);
    event misuse_information(bool commercialUse);
    event transfer_violation(bool thirdPartyTransfer);
    event StateTransition(State from, State to);

    constructor() {
        partyAName = "Beike Internet Security Technology Co., Ltd.";
        partyBName = "Baidu Online Network Technology (Beijing) Co., Ltd.";
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        endDate = 1367366400; // 2013-05-01
        isRenewed = false;
        renewPeriod = 30 * 24 * 60 * 60; // 12 * 30 days
        terminationNoticePeriod = 30 * 24 * 60 * 60; // 30 days
        terminationNoticeDate = 0;
        terminationDate = 0;
        defaultTraffic = 0;
        nonDefaultTraffic = 0;
        partyARevenueShare = 0;
        revenueShareDefault = 0;
        revenueShareNonDefault = 0;
        isTerminated = false;
        isViolated = false;
        violationDetails = "";
        violationDate = 0;
        threshold = 50000;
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
        require(block.timestamp <= endDate - terminationNoticePeriod, "Renewal period has passed.");
        require(!isTerminated, "Contract is already terminated.");
        if (bothRenewDecision) {
            isRenewed = true;
            endDate += renewPeriod;
        } else {
            currentState = State.terminated;
            terminationDate = block.timestamp;
            isTerminated = true;
        }
        emit renew_decision(bothRenewDecision);
        emit StateTransition(State.active, currentState);
    }

    function breachContractNotice(uint revenueShare) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        partyARevenueShare = revenueShare;
        emit breach_contract_notice(revenueShare);
    }

    function breachContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(partyARevenueShare > 0, "Revenue share not set.");
        violationDate = block.timestamp;
        isViolated = true;
        safeTransfer(payable(partyA), partyARevenueShare * 30 / 100);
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
        emit revenue_share_calculation(defaultTraffic, nonDefaultTraffic);
    }

    function misuseInformation(bool commercialUse) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(commercialUse, "Commercial use is false.");
        violationDate = block.timestamp;
        violationDetails = "Commercial use of Party B's information";
        isViolated = true;
        currentState = State.violated;
        emit misuse_information(commercialUse);
        emit StateTransition(State.active, State.violated);
    }

    function transferViolation(bool thirdPartyTransfer) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(thirdPartyTransfer, "Third party transfer is false.");
        violationDate = block.timestamp;
        violationDetails = "Transfer of rights to third party";
        isViolated = true;
        currentState = State.violated;
        emit transfer_violation(thirdPartyTransfer);
        emit StateTransition(State.active, State.violated);
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        // implement safe transfer logic
    }
}

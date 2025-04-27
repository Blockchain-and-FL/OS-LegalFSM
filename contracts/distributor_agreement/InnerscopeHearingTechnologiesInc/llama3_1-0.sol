pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, violated, terminated }
    State public currentState;

    address public partyA;
    address public partyB;

    string public partyAName;
    string public partyBName;

    bool public partyASigned;
    bool public partyBSigned;

    uint public executionDate;
    uint public endDate;
    uint public effectivePeriod;
    uint public renewalPeriod;
    uint public terminationNoticePeriod;

    bool public performanceGoalsAgreed;
    bool public minimumPerformanceCheck;
    bool public writtenApprovalForCompetition;
    bool public trademarkUsage;
    bool public isRenewed;

    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public violationDate;

    string public territory;
    bool public exclusiveRights;
    string public intellectualPropertyRights;

    event sign_agreement();
    event evaluate_performance();
    event check_renewal_eligibility();
    event check_minimum_performance();
    event acquire_approval_Competition();
    event engage_competition();
    event notify_termination();
    event terminate_after_notice();
    event report_product_improvement();
    event acquire_approval_trademarkUsage();
    event trademark_usage_violation();
    event StateTransition(State, State);

    constructor() {
        partyAName = "Erchonia Corporation";
        partyBName = "InnerScope Hearing Technologies Inc(Distributor)";
        partyASigned = false;
        partyBSigned = false;
        executionDate = 0;
        endDate = 0;
        effectivePeriod = 3 years;
        renewalPeriod = 3 years;
        terminationNoticePeriod = 90 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        violationDate = 0;
        territory = "Defined in Exhibit B";
        exclusiveRights = true;
        intellectualPropertyRights = partyAName;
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
            endDate = executionDate + effectivePeriod;
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function evaluatePerformance(bool performanceGoalsAgreedResult) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        performanceGoalsAgreed = performanceGoalsAgreedResult;
        emit evaluate_performance();
    }

    function checkRenewalEligibility() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(performanceGoalsAgreed, "Performance goals not agreed.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Renewal period passed.");
        isRenewed = true;
        endDate += renewalPeriod;
        emit check_renewal_eligibility();
    }

    function checkMinimumPerformance(bool minimumPerformanceCheckResult) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(!minimumPerformanceCheckResult, "Minimum performance check passed.");
        exclusiveRights = false;
        violationDate = block.timestamp;
        currentState = State.violated;
        emit check_minimum_performance();
        emit StateTransition(State.active, State.violated);
    }

    function acquireApprovalCompetition(bool writtenApprovalForCompetitionResult) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        writtenApprovalForCompetition = writtenApprovalForCompetitionResult;
        emit acquire_approval_Competition();
    }

    function engageCompetition() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(!writtenApprovalForCompetition, "Written approval for competition given.");
        violationDate = block.timestamp;
        currentState = State.violated;
        emit engage_competition();
        emit StateTransition(State.active, State.violated);
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAfterNotice() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination notice period not passed.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_after_notice();
        emit StateTransition(State.active, State.terminated);
    }

    function reportProductImprovement(string memory improvementDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        intellectualPropertyRights = partyAName;
        emit report_product_improvement();
    }

    function acquireApprovalTrademarkUsage(bool trademarkUsageResult) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        trademarkUsage = trademarkUsageResult;
        emit acquire_approval_trademarkUsage();
    }

    function trademarkUsageViolation() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(!trademarkUsage, "Trademark usage approved.");
        violationDate = block.timestamp;
        currentState = State.violated;
        emit trademark_usage_violation();
        emit StateTransition(State.active, State.violated);
    }
}

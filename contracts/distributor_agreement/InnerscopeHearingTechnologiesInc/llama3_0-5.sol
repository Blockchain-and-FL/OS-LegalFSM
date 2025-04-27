pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, violated, terminated }
    State public currentState;

    address public partyA;
    address public partyB;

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
    event evaluate_performance(bool performanceGoalsAgreed);
    event check_renewal_eligibility();
    event check_minimum_performance(bool minimumPerformanceCheck);
    event acquire_approval_Competition(bool writtenApprovalForCompetition);
    event engage_competition();
    event notify_termination();
    event terminate_after_notice();
    event report_product_improvement(string improvementDetails);
    event acquire_approval_trademarkUsage(bool trademarkUsage);
    event trademark_usage_violation();
    event StateTransition(State from, State to);

    constructor() {
        currentState = State.draft;
        partyA = payable(msg.sender);
        partyB = payable(address(0)); // set partyB address
        effectivePeriod = 3 * 365 days;
        renewalPeriod = 3 * 365 days;
        terminationNoticePeriod = 90 days;
        territory = "Defined in Exhibit B";
        exclusiveRights = true;
        intellectualPropertyRights = "Erchonia Corporation";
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

    function evaluatePerformance(bool performanceGoalsAgreed) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        performanceGoalsAgreed = performanceGoalsAgreed;
        emit evaluate_performance(performanceGoalsAgreed);
    }

    function checkRenewalEligibility() public {
        require(currentState == State.active, "Invalid state transition.");
        require(performanceGoalsAgreed, "Performance goals not agreed.");
        require(block.timestamp <= endDate - 90 days, "Renewal period passed.");
        isRenewed = true;
        endDate = endDate + renewalPeriod;
        emit check_renewal_eligibility();
    }

    function checkMinimumPerformance(bool minimumPerformanceCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(!minimumPerformanceCheck, "Minimum performance check failed.");
        exclusiveRights = false;
        violationDate = block.timestamp;
        currentState = State.violated;
        emit check_minimum_performance(minimumPerformanceCheck);
        emit StateTransition(State.active, State.violated);
    }

    function acquireApprovalCompetition(bool writtenApprovalForCompetition) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        writtenApprovalForCompetition = writtenApprovalForCompetition;
        emit acquire_approval_Competition(writtenApprovalForCompetition);
    }

    function engageCompetition() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(!writtenApprovalForCompetition, "Competition approval not acquired.");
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
        intellectualPropertyRights = "Erchonia Corporation";
        emit report_product_improvement(improvementDetails);
    }

    function acquireApprovalTrademarkUsage(bool trademarkUsage) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        trademarkUsage = trademarkUsage;
        emit acquire_approval_trademarkUsage(trademarkUsage);
    }

    function trademarkUsageViolation() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(!trademarkUsage, "Trademark usage approval not acquired.");
        violationDate = block.timestamp;
        currentState = State.violated;
        emit trademark_usage_violation();
        emit StateTransition(State.active, State.violated);
    }
}

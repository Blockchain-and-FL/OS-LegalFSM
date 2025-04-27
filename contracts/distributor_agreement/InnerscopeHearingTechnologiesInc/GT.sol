// SPDX-License-Identifier: MIT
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
    uint256 public effectivePeriod = 3 * 365 days;
    uint256 public renewalPeriod = 3 * 365 days;
    bool public performanceGoalsAgreed;
    uint256 public terminationNoticePeriod = 90 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public violationDate;
    bool public isRenewed;
    bool public exclusiveRights=true;
    bool public minimumPerformanceCheck;
    bool public writtenApprovalForCompetition;
    bool public trademarkUsage;
    bool public trademarkUsage;

    string public territory;
    string public intellectualPropertyRights;

    event StateTransition(State from, State to);
    event sign_agreement();
    event evaluate_performance(bool agreed);
    event check_renewal_eligibility();
    event check_minimum_performance();
    event acquire_approval_Competition(bool approval);
    event engage_competition();
    event notify_termination();
    event terminate_after_notice();
    event report_product_improvement();
    event acquire_approval_trademarkUsage(bool approval);
    event trademark_usage_violation();

    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        currentState = State.draft;
    }

    modifier inState(State _state) {
        require(currentState == _state, "Invalid state");
        _;
    }

    modifier nonReentrant() {
        require(!isReentrancy, "Reentrancy detected");
        isReentrancy = true;
        _;
        isReentrancy = false;
    }

    bool private isReentrancy;

    function signAgreement() public inState(State.draft) nonReentrant {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        require(partyASigned && partyBSigned, "Both parties must sign");
        executionDate = block.timestamp;
        endDate = executionDate + effectivePeriod;
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function evaluatePerformance(bool _performanceGoalsAgreed) public inState(State.active) nonReentrant {
        require(msg.sender == partyA, "Unauthorized party");
        performanceGoalsAgreed = _performanceGoalsAgreed;
        emit evaluate_performance(performanceGoalsAgreed);
    }

    function checkRenewalEligibility() public inState(State.active) nonReentrant {
        require(performanceGoalsAgreed, "Performance goals not agreed");
        require(block.timestamp <= endDate - 90 days, "Renewal period passed");
        isRenewed = true;
        endDate = endDate + renewalPeriod;
        emit check_renewal_eligibility();
    }

    function checkMinimumPerformance(bool _minimumPerformanceCheck) public inState(State.active) nonReentrant {
        require(msg.sender == partyA, "Unauthorized party");
        require(!_minimumPerformanceCheck, "Minimum performance check failed");
        exclusiveRights = false;
        violationDate = block.timestamp;
        currentState = State.violated;
        emit check_minimum_performance();
        emit StateTransition(State.active, State.violated);
    }

    function engageCompetition(bool _writtenApprovalForCompetition) public inState(State.active) nonReentrant {
        require(msg.sender == partyB, "Unauthorized party");
        require(!_writtenApprovalForCompetition, "Competition engaged without approval");
        violationDate = block.timestamp;
        currentState = State.violated;
        emit engage_competition();
        emit StateTransition(State.active, State.violated);
    }

    function notifyTermination() public inState(State.active) nonReentrant {
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAfterNotice() public inState(State.active) nonReentrant {
        require(block.timestamp >= terminationNoticeDate + 90 days, "Termination notice period not passed");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_after_notice();
        emit StateTransition(State.active, State.terminated);
    }

    function reportProductImprovement(string memory _improvementDetails) public inState(State.active) nonReentrant {
        require(msg.sender == partyB, "Unauthorized party");
        intellectualPropertyRights = _improvementDetails;
        emit report_product_improvement();
    }

    function acquireApprovalTrademarkUsage(bool _trademarkUsage) public inState(State.active) nonReentrant {
        require(msg.sender == partyA, "Unauthorized party");
        trademarkUsage = _trademarkUsage;
        emit acquire_approval_trademarkUsage(trademarkUsage);
    }

    function trademarkUsageViolation(bool _trademarkUsage) public inState(State.active) nonReentrant {
        require(msg.sender == partyB, "Unauthorized party");
        require(!_trademarkUsage, "Trademark usage violation");
        violationDate = block.timestamp;
        currentState = State.violated;
        emit trademark_usage_violation();
        emit StateTransition(State.active, State.violated);
    }
}
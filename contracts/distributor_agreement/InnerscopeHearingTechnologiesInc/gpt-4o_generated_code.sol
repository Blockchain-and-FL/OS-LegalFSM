// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { draft, active, violated, terminated }
    State public currentState;

    address public partyA;
    address public partyB;
    bool public partyASigned;
    bool public partyBSigned;
    uint256 public executionDate;
    uint256 public endDate;
    uint256 public constant effectivePeriod = 3 * 365 days;
    uint256 public constant renewalPeriod = 3 * 365 days;
    bool public performanceGoalsAgreed;
    uint256 public constant terminationNoticePeriod = 90 days;
    uint256 public terminationNoticeDate;
    bool public exclusiveRights;
    bool public minimumPerformanceCheck;
    bool public writtenApprovalForCompetition;
    address public intellectualPropertyRights;
    bool public trademarkUsage;
    bool public isRenewed;
    uint256 public violationDate;

    event StateTransition(State from, State to);
    event SignAgreement();
    event EvaluatePerformance();
    event CheckRenewalEligibility();
    event CheckMinimumPerformance();
    event AcquireApprovalCompetition();
    event EngageCompetition();
    event NotifyTermination();
    event TerminateAfterNotice();
    event ReportProductImprovement();
    event AcquireApprovalTrademarkUsage();
    event TrademarkUsageViolation();

    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        exclusiveRights = true;
        intellectualPropertyRights = _partyA;
        currentState = State.draft;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized actor.");
        _;
    }

    modifier onlyPartyA() {
        require(msg.sender == partyA, "Unauthorized actor.");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Unauthorized actor.");
        _;
    }

    function signAgreement() public onlyEitherParty {
        require(currentState == State.draft, "Invalid state transition.");
        
        if (msg.sender == partyA) {
            partyASigned = true;
        }
        if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit SignAgreement();
    }

    function evaluatePerformance(bool _performanceGoalsAgreed) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        performanceGoalsAgreed = _performanceGoalsAgreed;
        emit EvaluatePerformance();
    }

    function checkRenewalEligibility() public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(performanceGoalsAgreed, "Performance goals not agreed.");
        require(block.timestamp >= endDate - 90 days, "Not within renewal period.");
        
        isRenewed = true;
        endDate += renewalPeriod;
        emit CheckRenewalEligibility();
    }

    function checkMinimumPerformance(bool _minimumPerformanceCheck) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(!_minimumPerformanceCheck, "Minimum performance check passed.");
        
        exclusiveRights = false;
        violationDate = block.timestamp;
        currentState = State.violated;
        emit CheckMinimumPerformance();
        emit StateTransition(State.active, State.violated);
    }

    function acquireApprovalCompetition(bool _writtenApprovalForCompetition) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        writtenApprovalForCompetition = _writtenApprovalForCompetition;
        emit AcquireApprovalCompetition();
    }

    function engageCompetition() public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(!writtenApprovalForCompetition, "Competition approval acquired.");
        
        violationDate = block.timestamp;
        currentState = State.violated;
        emit EngageCompetition();
        emit StateTransition(State.active, State.violated);
    }

    function notifyTermination() public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAfterNotice() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0 && block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Notice period not fulfilled.");
        
        currentState = State.terminated;
        emit TerminateAfterNotice();
        emit StateTransition(State.active, State.terminated);
    }

    function reportProductImprovement(address _intellectualPropertyRights) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        
        intellectualPropertyRights = _intellectualPropertyRights;
        emit ReportProductImprovement();
    }

    function acquireApprovalTrademarkUsage(bool _trademarkUsage) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        
        trademarkUsage = _trademarkUsage;
        emit AcquireApprovalTrademarkUsage();
    }

    function trademarkUsageViolation() public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(!trademarkUsage, "Trademark usage approved.");
        
        violationDate = block.timestamp;
        currentState = State.violated;
        emit TrademarkUsageViolation();
        emit StateTransition(State.active, State.violated);
    }
}
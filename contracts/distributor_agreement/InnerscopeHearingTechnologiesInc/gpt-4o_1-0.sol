// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractStateMachine {

    enum State { Draft, Active, Violated, Terminated }
    State public currentState;
    
    struct Party {
        address wallet;
        string name;
        bool signedAgreement;
    }

    Party public partyA;
    Party public partyB;

    uint public executionDate;
    uint public endDate;
    uint public effectivePeriod = 3 * 365 days;
    uint public renewalPeriod = 3 * 365 days;
    bool public performanceGoalsAgreed = false;
    uint public terminationNoticePeriod = 90 days;
    uint public terminationNoticeDate;
    string public territory = "Defined in Exhibit B";
    bool public exclusiveRights = true;
    bool public minimumPerformanceCheck = false;
    bool public writtenApprovalForCompetition = false;
    string public intellectualPropertyRights;
    bool public trademarkUsage = false;
    bool public isRenewed = false;
    uint public violationDate;

    event StateTransition(State indexed from, State indexed to);
    event SignAgreement();
    event EvaluatePerformance(bool performanceGoalsAgreed);
    event CheckRenewalEligibility();
    event CheckMinimumPerformance(bool minimumPerformanceCheck);
    event AcquireApprovalCompetition(bool writtenApprovalForCompetition);
    event EngageCompetition();
    event NotifyTermination();
    event TerminateAfterNotice();
    event ReportProductImprovement(string improvementDetails);
    event AcquireApprovalTrademarkUsage(bool trademarkUsage);
    event TrademarkUsageViolation();

    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Unauthorized: Not partyA");
        _;
    }
    
    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized: Not partyB");
        _;
    }
    
    modifier onlyEitherParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized: Not a party");
        _;
    }

    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party(_partyAWallet, "Erchonia Corporation", false);
        partyB = Party(_partyBWallet, "InnerScope Hearing Technologies Inc(Distributor)", false);
        intellectualPropertyRights = partyA.name;
        currentState = State.Draft;
    }

    function signAgreement() public onlyEitherParty {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signedAgreement = true;
        }
        if (msg.sender == partyB.wallet) {
            partyB.signedAgreement = true;
        }
        if (partyA.signedAgreement && partyB.signedAgreement) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit SignAgreement();
    }

    function evaluatePerformance(bool _performanceGoalsAgreed) public onlyPartyA {
        require(currentState == State.Active, "Invalid state.");
        performanceGoalsAgreed = _performanceGoalsAgreed;
        emit EvaluatePerformance(performanceGoalsAgreed);
    }

    function checkRenewalEligibility() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state.");
        require(performanceGoalsAgreed, "Performance goals not agreed.");
        require(block.timestamp >= endDate - 90 days && block.timestamp <= endDate, "Not within renewal period.");
        isRenewed = true;
        endDate = endDate + renewalPeriod;
        emit CheckRenewalEligibility();
    }

    function checkMinimumPerformance(bool _minimumPerformanceCheck) public onlyPartyA {
        require(currentState == State.Active, "Invalid state.");
        require(!_minimumPerformanceCheck, "Minimum performance requirement met.");
        minimumPerformanceCheck = _minimumPerformanceCheck;
        exclusiveRights = false;
        violationDate = block.timestamp;
        currentState = State.Violated;
        emit CheckMinimumPerformance(minimumPerformanceCheck);
        emit StateTransition(State.Active, State.Violated);
    }

    function acquireApprovalCompetition(bool _writtenApprovalForCompetition) public onlyPartyA {
        require(currentState == State.Active, "Invalid state.");
        writtenApprovalForCompetition = _writtenApprovalForCompetition;
        emit AcquireApprovalCompetition(writtenApprovalForCompetition);
    }

    function engageCompetition() public onlyPartyB {
        require(currentState == State.Active, "Invalid state.");
        require(!writtenApprovalForCompetition, "Written approval for competition already obtained.");
        violationDate = block.timestamp;
        currentState = State.Violated;
        emit EngageCompetition();
        emit StateTransition(State.Active, State.Violated);
    }

    function notifyTermination() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAfterNotice() public {
        require(currentState == State.Active, "Invalid state.");
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination notice period not passed.");
        currentState = State.Terminated;
        emit TerminateAfterNotice();
        emit StateTransition(State.Active, State.Terminated);
    }

    function reportProductImprovement(string memory improvementDetails) public onlyPartyB {
        require(currentState == State.Active, "Invalid state.");
        intellectualPropertyRights = partyA.name;
        emit ReportProductImprovement(improvementDetails);
    }

    function acquireApprovalTrademarkUsage(bool _trademarkUsage) public onlyPartyA {
        require(currentState == State.Active, "Invalid state.");
        trademarkUsage = _trademarkUsage;
        emit AcquireApprovalTrademarkUsage(trademarkUsage);
    }

    function trademarkUsageViolation() public onlyPartyB {
        require(currentState == State.Active, "Invalid state.");
        require(!trademarkUsage, "Trademark usage is approved.");
        violationDate = block.timestamp;
        currentState = State.Violated;
        emit TrademarkUsageViolation();
        emit StateTransition(State.Active, State.Violated);
    }
}
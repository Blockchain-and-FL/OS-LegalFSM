pragma solidity ^0.8.0;

contract DistributionAgreement {

    struct Party {
        string name;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public constant effectivePeriod = 3 * 365 days;
    uint256 public constant renewalPeriod = 3 * 365 days;
    bool public performanceGoalsAgreed;
    uint256 public constant terminationNoticePeriod = 90 days;
    uint256 public terminationNoticeDate;
    string public territory;
    bool public exclusiveRights;
    bool public minimumPerformanceCheck;
    bool public writtenApprovalForCompetition;
    string public intellectualPropertyRights;
    bool public trademarkUsage;
    bool public isRenewed;

    uint256 public violationDate;
    uint256 public terminationDate;

    enum State { draft, active, terminated, violated }
    State public currentState;


    event StateTransition(State from, State to);
    event AgreementSigned(address by);
    event PerformanceEvaluated();
    event RenewalEligibilityChecked();
    event MinimumPerformanceChecked();
    event ApprovalForCompetitionAcquired();
    event CompetitionEngaged();
    event TerminationNotified();
    event AgreementTerminated();
    event ProductImprovementReported(string details);
    event ApprovalForTrademarkUsageAcquired();
    event TrademarkUsageViolation();


    constructor() {
        partyA.name = "Erchonia Corporation";
        partyB.name = "InnerScope Hearing Technologies Inc(Distributor)";
        territory = "Defined in Exhibit B";
        exclusiveRights = true;
        intellectualPropertyRights = partyA.name;
        currentState = State.draft;
    }

    modifier onlyPartyA() {
        require(msg.sender == address(this), "Only partyA can call this function."); // Placeholder. In real world, this needs proper address handling
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender != address(this), "Only partyB can call this function."); // Placeholder. In real world, this needs proper address handling. The opposite of address this is used just to differentiate here
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == address(this) || msg.sender != address(this), "Only involved parties can call this function."); // Placeholder. In production, this needs well-defined address checks
        _;
    }

    function signAgreement() external onlyEitherParty {
        require(currentState == State.draft, "Agreement can only be signed in draft state.");

        if (msg.sender == address(this)) { // Stand-in for partyA verification
            partyA.signed = true;
        } else { // Stand-in for partyB verification
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            _transitionTo(State.active);
        }
        emit AgreementSigned(msg.sender);
    }

    function evaluatePerformance(bool _performanceGoalsAgreed) external onlyPartyA {
        require(currentState == State.active, "Performance can only be evaluated in active state.");
        performanceGoalsAgreed = _performanceGoalsAgreed;
        emit PerformanceEvaluated();
    }

    function checkRenewalEligibility() external onlyEitherParty {
        require(currentState == State.active, "Renewal eligibility can only be checked in active state.");
        require(performanceGoalsAgreed, "Performance goals must be agreed upon for renewal.");
        require(block.timestamp + 90 days >= endDate, "Renewal can only be checked within 90 days before endDate.");

        isRenewed = true;
        endDate = endDate + renewalPeriod;
        emit RenewalEligibilityChecked();
    }

    function checkMinimumPerformance(bool _minimumPerformanceCheck) external onlyPartyA {
        require(currentState == State.active, "Minimum performance can only be checked in active state.");
        minimumPerformanceCheck = _minimumPerformanceCheck;
        if (!minimumPerformanceCheck) {
            exclusiveRights = false;
            violationDate = block.timestamp;
            _transitionTo(State.violated);
        }
        emit MinimumPerformanceChecked();
    }


    function acquireApprovalForCompetition(bool _writtenApprovalForCompetition) external onlyPartyA {
        require(currentState == State.active, "Approval can only be acquired in active state.");
        writtenApprovalForCompetition =  _writtenApprovalForCompetition;
        emit ApprovalForCompetitionAcquired();
    }

    function engageCompetition() external onlyPartyB {
      require(currentState == State.active, "Competition can only be engaged in active state.");
      require(!writtenApprovalForCompetition, "Written approval is required for competition.");
        violationDate = block.timestamp;
        _transitionTo(State.violated);
      emit CompetitionEngaged();

    }


    function notifyTermination() external onlyEitherParty {
        require(currentState == State.active, "Termination can only be notified in active state.");
        terminationNoticeDate = block.timestamp;
        emit TerminationNotified();
    }

    function terminateAfterNotice() external {
        require(currentState == State.active, "Agreement can only be terminated in active state.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination notice period must be over.");
        terminationDate = block.timestamp;
        _transitionTo(State.terminated);
        emit AgreementTerminated();
    }

    function reportProductImprovement(string memory _improvementDetails) external onlyPartyB {
        require(currentState == State.active, "Product improvement can only be reported in active state.");
        intellectualPropertyRights = partyA.name;
        emit ProductImprovementReported(_improvementDetails);

    }

    function acquireApprovalForTrademarkUsage(bool _trademarkUsage) external onlyPartyA {
        require(currentState == State.active, "Trademark usage approval can only be acquired in active state.");
        trademarkUsage = _trademarkUsage;
        emit ApprovalForTrademarkUsageAcquired();
    }

    function trademarkUsageViolation() external onlyPartyB {
        require(currentState == State.active, "Trademark usage can only be violated in active state.");
        require(!trademarkUsage, "Trademark usage must be false to violate.");
        violationDate = block.timestamp;
        _transitionTo(State.violated);
        emit TrademarkUsageViolation();
    }

    function _transitionTo(State nextState) internal {
        emit StateTransition(currentState, nextState);
        currentState = nextState;
    }


}
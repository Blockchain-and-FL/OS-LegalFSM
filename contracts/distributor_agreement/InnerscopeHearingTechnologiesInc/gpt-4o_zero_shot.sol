// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {
    
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;
    
    struct Party {
        string name;
        bool signed;
    }
    
    Party public partyA = Party("Erchonia Corporation", false);
    Party public partyB = Party("InnerScope Hearing Technologies Inc(Distributor)", false);

    uint256 public executionDate;
    uint256 public endDate;
    uint256 constant effectivePeriod = 3 * 365 days;
    uint256 constant renewalPeriod = 3 * 365 days;
    bool public performanceGoalsAgreed = false;
    uint256 constant terminationNoticePeriod = 90 days;
    uint256 public terminationNoticeDate;
    string constant territory = "Defined in Exhibit B";
    bool public exclusiveRights = true;
    bool public minimumPerformanceCheck = false;
    bool public writtenApprovalForCompetition = false;
    string public intellectualPropertyRights = partyA.name;
    bool public trademarkUsage = false;
    bool public isRenewed = false;
    uint256 public violationDate;
    
    event AgreementSigned(address actor);
    event PerformanceEvaluated(bool performanceGoalsAgreed);
    event RenewalEligibilityChecked(bool isRenewed);
    event MinimumPerformanceChecked(bool minimumPerformanceCheck);
    event CompetitionApprovalAcquired(bool writtenApprovalForCompetition);
    event NotificationOfTermination();
    event AgreementTerminated(uint256 terminationDate);
    event ProductImprovementReported(string intellectualPropertyRights);
    event TrademarkApprovalAcquired(bool trademarkUsage);
    event TrademarkViolation(uint256 violationDate);

    modifier onlyInState(State state) {
        require(currentState == state, "Invalid state");
        _;
    }

    modifier onlyParty() {
        require(msg.sender == address(this), "Invalid actor");
        _;
    }

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public onlyInState(State.Draft) {
        if (msg.sender == address(0x1)) {  // Assume address(0x1) is partyA
            partyA.signed = true;
        } else if (msg.sender == address(0x2)) {  // Assume address(0x2) is partyB
            partyB.signed = true;
        }
        emit AgreementSigned(msg.sender);
        
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
        }
    }

    function evaluatePerformance(bool _performanceGoalsAgreed) public onlyInState(State.Active) {
        require(msg.sender == address(0x1), "Only partyA can evaluate performance");  // Assume partyA's address is 0x1
        performanceGoalsAgreed = _performanceGoalsAgreed;
        emit PerformanceEvaluated(performanceGoalsAgreed);
    }

    function checkRenewalEligibility() public onlyInState(State.Active) {
        require(performanceGoalsAgreed && block.timestamp >= endDate - 90 days, "Renewal conditions not met");
        isRenewed = true;
        endDate += renewalPeriod;
        emit RenewalEligibilityChecked(isRenewed);
    }

    function checkMinimumPerformance(bool _minimumPerformanceCheck) public onlyInState(State.Active) {
        require(msg.sender == address(0x1), "Only partyA can check minimum performance"); // Assume partyA's address is 0x1
        minimumPerformanceCheck = _minimumPerformanceCheck;
        if (!minimumPerformanceCheck) {
            exclusiveRights = false;
            violationDate = block.timestamp;
            currentState = State.Violated;
            emit MinimumPerformanceChecked(minimumPerformanceCheck);
        }
    }

    function acquireApprovalCompetition(bool _writtenApproval) public onlyInState(State.Active) {
        require(msg.sender == address(0x1), "Only partyA can acquire competition approval"); // Assume partyA's address is 0x1
        writtenApprovalForCompetition = _writtenApproval;
        emit CompetitionApprovalAcquired(writtenApprovalForCompetition);
    }

    function engageCompetition() public onlyInState(State.Active) {
        require(msg.sender == address(0x2), "Only partyB can engage in competition without approval"); // Assume partyB's address is 0x2
        require(!writtenApprovalForCompetition, "Competition already approved");
        violationDate = block.timestamp;
        currentState = State.Violated;
    }

    function notifyTermination() public onlyInState(State.Active) onlyParty {
        terminationNoticeDate = block.timestamp;
        emit NotificationOfTermination();
    }

    function terminateAfterNotice() public onlyInState(State.Active) {
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination period not yet elapsed");
        currentState = State.Terminated;
        emit AgreementTerminated(block.timestamp);
    }

    function reportProductImprovement(string memory _improvementDetails) public onlyInState(State.Active) {
        require(msg.sender == address(0x2), "Only partyB can report product improvements"); // Assume partyB's address is 0x2
        intellectualPropertyRights = partyA.name;  // Reset to partyA.name on improvement report
        emit ProductImprovementReported(intellectualPropertyRights);
    }

    function acquireApprovalTrademarkUsage(bool _trademarkUsage) public onlyInState(State.Active) {
        require(msg.sender == address(0x1), "Only partyA can approve trademark usage"); // Assume partyA's address is 0x1
        trademarkUsage = _trademarkUsage;
        emit TrademarkApprovalAcquired(trademarkUsage);
    }

    function trademarkUsageViolation() public onlyInState(State.Active) {
        require(msg.sender == address(0x2), "Only partyB can violate trademark usage"); // Assume partyB's address is 0x2
        require(!trademarkUsage, "Trademark usage already approved");
        violationDate = block.timestamp;
        currentState = State.Violated;
        emit TrademarkViolation(violationDate);
    }
}

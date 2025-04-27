// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Violated, Terminated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA = Party("Erchonia Corporation", 0x123... /* replace with actual address */, false);
    Party public partyB = Party("InnerScope Hearing Technologies Inc(Distributor)", 0x456... /* replace with actual address */, false);

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public constant effectivePeriod = 3 * 365 days;
    uint256 public constant renewalPeriod = 3 * 365 days;
    bool public performanceGoalsAgreed = false;
    uint256 public constant terminationNoticePeriod = 90 days;
    uint256 public terminationNoticeDate;
    string public territory = "Defined in Exhibit B";
    bool public exclusiveRights = true;
    bool public minimumPerformanceCheck = false;
    bool public writtenApprovalForCompetition = false;
    string public intellectualPropertyRights = partyA.name;
    bool public trademarkUsage = false;
    bool public isRenewed = false;

    event StateTransition(State from, State to);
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

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

        emit sign_agreement();
    }

    function evaluatePerformance(bool _performanceGoalsAgreed) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        performanceGoalsAgreed = _performanceGoalsAgreed;
        emit evaluate_performance();
    }

    function checkRenewalEligibility() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(performanceGoalsAgreed, "Performance goals not agreed.");
        require(block.timestamp >= endDate - 90 days, "Not within renewal period.");
        isRenewed = true;
        endDate += renewalPeriod;
        emit check_renewal_eligibility();
    }

    function checkMinimumPerformance(bool _minimumPerformanceCheck) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!_minimumPerformanceCheck, "Minimum performance check passed.");

        minimumPerformanceCheck = _minimumPerformanceCheck;
        exclusiveRights = false;
        currentState = State.Violated;
        emit check_minimum_performance();
        emit StateTransition(State.Active, State.Violated);
    }

    function acquireApprovalCompetition(bool _writtenApprovalForCompetition) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        writtenApprovalForCompetition = _writtenApprovalForCompetition;
        emit acquire_approval_Competition();
    }

    function engageCompetition() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(!writtenApprovalForCompetition, "Competition approval already granted.");

        currentState = State.Violated;
        emit engage_competition();
        emit StateTransition(State.Active, State.Violated);
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAfterNotice() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination period not met.");
        currentState = State.Terminated;
        emit terminate_after_notice();
        emit StateTransition(State.Active, State.Terminated);
    }

    function reportProductImprovement(string memory _improvementDetails) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        intellectualPropertyRights = partyA.name;
        emit report_product_improvement();
    }

    function acquireApprovalTrademarkUsage(bool _trademarkUsage) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        trademarkUsage = _trademarkUsage;
        emit acquire_approval_trademarkUsage();
    }

    function trademarkUsageViolation() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(!trademarkUsage, "Trademark usage already approved.");

        currentState = State.Violated;
        emit trademark_usage_violation();
        emit StateTransition(State.Active, State.Violated);
    }
}

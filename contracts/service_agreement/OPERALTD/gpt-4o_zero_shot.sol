pragma solidity ^0.8.0;

contract FSMContract {
    // State definitions
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    // Parties
    string public constant partyA = "PC Financial Services Private Limited";
    string public constant partyB = "Mobimagic Co., Ltd.";
    bool public partyASigned = false;
    bool public partyBSigned = false;

    // Contract details
    uint256 public constant effectivePeriod = 365 days;
    bool public isTerminated = false;
    uint256 public constant terminationNoticePeriod = 30 days;
    bool public isRenewed = false;
    bool public dataProtectionComplied = true;
    uint256 public totalLiability = 0;
    uint256 public constant maxLiability = 10000;
    bool public rbiAuditStatus = false;

    // Dates
    uint256 public serviceStart = 1554076800; // 2019-04-01
    uint256 public serviceEnd = 1585526400;   // 2020-03-30
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public signDate;

    // Violations
    string[] public violations;

    // Events
    event StateChange(State from, State to);
    event AgreementSigned(string party, uint256 date);
    event ContractRenewed(uint256 newServiceEnd);
    event TerminationNotified(uint256 noticeDate);
    event AgreementTerminated(uint256 terminationDate);
    event DataProtectionViolation(string message);
    event DataLossDetected();
    event LiabilityClaimed(uint256 liability);
    event IPRInfringement(string message);
    event AuditRequested();

    constructor() {
        currentState = State.Draft;
    }

    modifier onlyState(State _state) {
        require(currentState == _state, "Invalid state for this action");
        _;
    }

    modifier withinTerminationNoticePeriod() {
        require(block.timestamp <= serviceEnd - terminationNoticePeriod, "Termination notice period elapsed");
        _;
    }

    modifier beforeServiceEnd() {
        require(block.timestamp <= serviceEnd, "Service has ended");
        _;
    }

    // Transitions for Draft state
    function signAgreement(string memory actor) public onlyState(State.Draft) {
        if (keccak256(abi.encodePacked(actor)) == keccak256(abi.encodePacked(partyA))) {
            partyASigned = true;
        }
        if (keccak256(abi.encodePacked(actor)) == keccak256(abi.encodePacked(partyB))) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            currentState = State.Active;
            signDate = block.timestamp;
            emit AgreementSigned(actor, block.timestamp);
            emit StateChange(State.Draft, State.Active);
        }
    }

    // Transitions for Active state
    function contractRenewalCheck() public onlyState(State.Active) {
        require(block.timestamp > serviceEnd && !isTerminated, "Renewal not applicable");
        isRenewed = true;
        serviceEnd += effectivePeriod;
        emit ContractRenewed(serviceEnd);
    }

    function notifyTermination() public onlyState(State.Active) withinTerminationNoticePeriod {
        terminationNoticeDate = block.timestamp;
        emit TerminationNotified(terminationNoticeDate);
    }

    function terminateAgreement() public onlyState(State.Active) beforeServiceEnd {
        require(terminationNoticeDate != 0, "Termination notice not given");
        currentState = State.Terminated;
        terminationDate = block.timestamp;
        isTerminated = true;
        emit AgreementTerminated(terminationDate);
        emit StateChange(State.Active, State.Terminated);
    }

    function dataProtectionCheck(bool compliance) public onlyState(State.Active) {
        require(!compliance, "Data protection compliant");
        currentState = State.Violated;
        violations.push("Data protection non-compliance");
        // Assume an arbitrary penalty value
        totalLiability += 2000;
        emit DataProtectionViolation("Data protection non-compliance");
        emit StateChange(State.Active, State.Violated);
    }

    function requestRBIApproval() public onlyState(State.Active) {
        // Grant access hypothetical in blockchain context
        rbiAuditStatus = true;
        emit AuditRequested();
    }

    function dataLossDetected(bool dataLoss) public onlyState(State.Active) {
        require(dataLoss, "No data loss detected");
        currentState = State.Violated;
        violations.push("Data retention issue");
        emit DataLossDetected();
        emit StateChange(State.Active, State.Violated);
    }

    function liabilityClaim(uint256 _liability) public onlyState(State.Active) {
        require(_liability > maxLiability, "Liability within acceptable limits");
        currentState = State.Violated;
        violations.push("Accumulated loss more than maximum liability");
        emit LiabilityClaimed(_liability);
        emit StateChange(State.Active, State.Violated);
    }

    function ipInfringementDetected() public onlyState(State.Active) {
        violations.push("IP infringement");
        if (block.timestamp > serviceEnd) {
            isTerminated = true;
        }
        currentState = State.Violated;
        emit IPRInfringement("IP infringement");
        emit StateChange(State.Active, State.Violated);
    }
}
pragma solidity ^0.8.0;

contract Agreement {

    struct Party {
        string name;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    uint256 public executionDate;
    uint256 public endDate;
    uint256 public effectivePeriod;
    string public governingLaw;
    bool public exclusiveRights;
    uint256 public userDataUseLimit;
    bool public dataUseViolated;

    uint256[] public trafficMilestones;
    uint256[] public trafficThresholds;
    bool[] public trafficAchievementStatus;
    uint256 public siteLaunchDate;
    uint256 public revenueSharingThreshold;
    uint256 public revenueSharingRate;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    string public violationDetails;
    uint256 public violationDate;
    bool public isTerminated;
    uint256 public dataProtectionPeriod;
    bool public transferStatus;
    bool public auditable;

    enum State { Draft, Active, Violated, Terminated }
    State public currentState;

    event StateChanged(State newState);
    event ViolationOccurred(string violationDetails);
    event RevenueShared(uint256 amount);
    event TerminationNotified();
    event AgreementTerminated();
    event AuditPerformed();

    constructor() {
        partyA.name = "HCI";
        partyB.name = "MLX";
        executionDate = 1002879600 ; // "1999-09-01" Assuming a timestamp representation
        effectivePeriod = 2 * 365 days;
        governingLaw = "Ontario, Canada";
        exclusiveRights = true;
        userDataUseLimit = 6 * 30 days;
        trafficMilestones = [90 days, 180 days, 365 days];
        trafficThresholds = [10000, 20000, 50000];
        trafficAchievementStatus = [true, true, true];
        revenueSharingThreshold = 100000;
        revenueSharingRate = 5000; // Representing 50% as a basis point value
        terminationNoticePeriod = 30 days;
        dataProtectionPeriod = 6 * 30 days;
        auditable = true;
        currentState = State.Draft;
    }

    modifier onlyParty(string memory _partyName) {
        require(
            keccak256(bytes(msg.sender)) == keccak256(bytes(partyA.name)) ||
            keccak256(bytes(msg.sender)) == keccak256(bytes(partyB.name)),
            "Only parties to the agreement can call this function."
    
        );
        _; // original function body will go here
    }



    function signAgreement() public onlyParty(msg.sender) {
        require(currentState == State.Draft, "Agreement is not in draft state.");

        if (keccak256(bytes(msg.sender)) == keccak256(bytes(partyA.name))) {
            partyA.signed = true;
        } else if (keccak256(bytes(msg.sender)) == keccak256(bytes(partyB.name))) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit StateChanged(currentState);
        }
    }

    function launchSite(uint256 _siteLaunchDate) public onlyParty(msg.sender) {
        require(currentState == State.Active, "Agreement is not in active state.");
        siteLaunchDate = _siteLaunchDate;
    }

    function checkTraffic(uint256 _milestoneIndex, uint256 _actualTraffic) public onlyParty(msg.sender) {
        require(currentState == State.Active, "Agreement is not in active state.");
        require(_milestoneIndex < trafficMilestones.length, "Invalid milestone index.");
        require(block.timestamp > siteLaunchDate + trafficMilestones[_milestoneIndex], "Milestone not yet reached.");

        if (_actualTraffic < trafficThresholds[_milestoneIndex]) {
            trafficAchievementStatus[_milestoneIndex] = false;
            violationDate = block.timestamp;
            violationDetails = "Traffic milestone not achieved.";
            currentState = State.Violated;
            emit StateChanged(currentState);
            emit ViolationOccurred(violationDetails);
        }
    }

    function shareRevenue(uint256 _revenue) public onlyParty(msg.sender) {
        require(currentState == State.Active, "Agreement is not in active state.");
        require(_revenue > revenueSharingThreshold, "Revenue is below the sharing threshold.");

        uint256 extraRevenue = _revenue - revenueSharingThreshold;
        uint256 sharedRevenue = (extraRevenue * revenueSharingRate) / 10000; // Divide by 10000 to handle basis points.

        // Placeholder for transfer logic - replace with actual transfer mechanism
        transferStatus=true; // Example: Assuming a successful transfer

         emit RevenueShared(sharedRevenue);    
    }


    function dataUsageCheck(bool _dataUseViolated) public onlyParty(partyB.name) {
        require(currentState == State.Active, "Agreement is not in active state.");
         // Guard condition omitted due to ambiguity in FSM definition. Requires clarification regarding usage of <terminationDate> in active state
        if (_dataUseViolated) {
            violationDate = block.timestamp;
            violationDetails = "Unauthorized data usage.";
            currentState = State.Violated;
            emit StateChanged(currentState);
            emit ViolationOccurred(violationDetails);
        }
    }

    function checkExclusivity() public onlyParty(partyA.name) {
        require(currentState == State.Active, "Agreement is not in active state.");
        require(!exclusiveRights, "Exclusivity rights are not violated.");

        violationDate = block.timestamp;
        violationDetails = "Violation of exclusivity rights.";
        currentState = State.Violated;
        emit StateChanged(currentState);
        emit ViolationOccurred(violationDetails);
    }

    function notifyTermination() public onlyParty(msg.sender) {
        require(currentState == State.Active, "Agreement is not in active state.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Termination notice period has passed.");

        terminationNoticeDate = block.timestamp;
        emit TerminationNotified();
    }


    function terminateAgreement() public onlyParty(msg.sender) { // Adjusted to accept caller
        require(currentState == State.Active, "Agreement is not in active state.");
        require(block.timestamp < endDate, "Agreement has already expired.");
        require(terminationNoticeDate != 0, "Termination notice has not been sent.");


        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateChanged(currentState);
        emit AgreementTerminated();
    }

    function performAudit() public onlyParty(msg.sender) {
        require(currentState == State.Active, "Agreement is not in active state.");
        require(auditable, "Agreement is not auditable.");

        // Placeholder for audit logic
        emit AuditPerformed();
    }
}
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {

    enum State { draft, active, violated, terminated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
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

    event AgreementSigned();
    event SiteLaunched(uint256 siteLaunchDate);
    event TrafficChecked();
    event RevenueShared();
    event DataUsageChecked();
    event ExclusivityChecked();
    event TerminationNotified();
    event AgreementTerminated();
    event AuditPerformed();

    modifier onlyInState(State expectedState) {
        require(currentState == expectedState, "Invalid state operation.");
        _;
    }

    constructor() {
        partyA = Party("HCI", msg.sender, false);
        // Assuming msg.sender is partyA's wallet for contract initialization (adjust as needed)
        // partyB's wallet should be set by an external function call later
        partyB = Party("MLX", address(0), false);
        
        executionDate = 936057600; // 1999-09-01 in UNIX timestamp
        effectivePeriod = 2 * 365 days;
        governingLaw = "Ontario, Canada";
        exclusiveRights = true;
        userDataUseLimit = 6 * 30 days;
        dataUseViolated = false;

        trafficMilestones = [90 days, 180 days, 365 days];
        trafficThresholds = [10000, 20000, 50000];
        trafficAchievementStatus = [true, true, true];
        siteLaunchDate = 0;

        revenueSharingThreshold = 100000;
        revenueSharingRate = 50;
        terminationNoticePeriod = 30 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        violationDetails = "";
        violationDate = 0;
        isTerminated = false;
        dataProtectionPeriod = 6 * 30 days;
        transferStatus = false;
        auditable = true;
        
        currentState = State.draft;
    }

    function signAgreement() public onlyInState(State.draft) {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            currentState = State.active;
            
            emit AgreementSigned();
        }
    }

    function launchSite(uint256 _siteLaunchDate) public onlyInState(State.active) {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        siteLaunchDate = _siteLaunchDate;
        emit SiteLaunched(_siteLaunchDate);
    }

    function checkTraffic(uint256 milestoneIndex, uint256 actualTraffic) public onlyInState(State.active) {
        require(block.timestamp > siteLaunchDate + trafficMilestones[milestoneIndex], "Milestone period not met.");
        require(milestoneIndex < trafficMilestones.length, "Invalid milestone index.");
        
        if (actualTraffic < trafficThresholds[milestoneIndex]) {
            trafficAchievementStatus[milestoneIndex] = false;
            violationDate = block.timestamp;
            violationDetails = "Traffic milestone not achieved.";
            currentState = State.violated;
        }
        emit TrafficChecked();
    }

    function shareRevenue(uint256 revenue) public onlyInState(State.active) {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(revenue > revenueSharingThreshold, "Revenue below sharing threshold.");

        uint256 extraRevenue = revenue - revenueSharingThreshold;
        uint256 sharedRevenue = (extraRevenue * revenueSharingRate) / 100;

        payable(partyA.wallet).transfer(sharedRevenue / 2);
        payable(partyB.wallet).transfer(sharedRevenue / 2);

        emit RevenueShared();
    }

    function dataUsageCheck(bool _dataUseViolated) public onlyInState(State.active) {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= terminationDate + dataProtectionPeriod, "Data protection period ended.");

        if (_dataUseViolated) {
            violationDate = block.timestamp;
            violationDetails = "Unauthorized data usage.";
            currentState = State.violated;
        }
        emit DataUsageChecked();
    }

    function checkExclusivity() public onlyInState(State.active) {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!exclusiveRights, "Exclusive rights enforced.");

        violationDate = block.timestamp;
        violationDetails = "Violation of exclusivity rights.";
        currentState = State.violated;
        emit ExclusivityChecked();
    }

    function notifyTermination() public onlyInState(State.active) {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= (executionDate + effectivePeriod) - terminationNoticePeriod, "Termination notice period exceeded.");

        terminationNoticeDate = block.timestamp;
        currentState = State.terminated;
        emit TerminationNotified();
    }

    function terminateAgreement() public onlyInState(State.active) {
        require(block.timestamp <= executionDate + effectivePeriod, "Agreement period ended.");
        require(terminationNoticeDate != 0, "No termination notice given.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit AgreementTerminated();
    }

    function performAudit() public onlyInState(State.active) {
        require(auditable, "Audit not permitted.");
        // Simulating audit with event log
        emit AuditPerformed();
    }
}
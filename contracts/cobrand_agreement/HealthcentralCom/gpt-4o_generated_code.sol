// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Violated, Terminated }

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    State public currentState;
    Party public partyA = Party("HCI", msg.sender, false);
    Party public partyB = Party("MLX", address(0), false); // Assume wallet for partyB is set later
    uint256 public executionDate = 936057600; // "1999-09-01" as UNIX timestamp
    uint256 public effectivePeriod = 2 * 365 days;
    uint256 public userDataUseLimit = 6 * 30 days;
    uint256[] public trafficMilestones = [90 days, 180 days, 365 days];
    uint256[] public trafficThresholds = [10000, 20000, 50000];
    bool[] public trafficAchievementStatus = [true, true, true];
    uint256 public revenueSharingThreshold = 100000;
    uint256 public revenueSharingRate = 50;
    uint256 public terminationNoticePeriod = 30 days;
    uint256 public dataProtectionPeriod = 6 * 30 days;
    bool public exclusiveRights = true;
    bool public auditable = true;

    uint256 public siteLaunchDate;
    uint256 public endDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public violationDate;
    
    string public violationDetails;
    bool public isTerminated;
    bool public dataUseViolated;
    
    modifier onlyInState(State state) {
        require(currentState == state, "Invalid state transition.");
        _;
    }
    
    modifier onlyEitherParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    event StateTransition(State from, State to);
    event SignAgreement();
    event LaunchSite(uint256 siteLaunchDate);
    event CheckTraffic(uint256 milestoneIndex, uint256 actualTraffic);
    event ShareRevenue(uint256 revenue);
    event DataUsageCheck(bool dataUseViolated);
    event CheckExclusivity();
    event NotifyTermination();
    event TerminateAgreement();
    event PerformAudit();

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public onlyInState(State.Draft) onlyEitherParty {
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        
        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit SignAgreement();
    }

    function launchSite(uint256 _siteLaunchDate) public onlyInState(State.Active) onlyEitherParty {
        siteLaunchDate = _siteLaunchDate;
        emit LaunchSite(siteLaunchDate);
    }

    function checkTraffic(uint256 milestoneIndex, uint256 actualTraffic) public onlyInState(State.Active) {
        require(siteLaunchDate + trafficMilestones[milestoneIndex] <= block.timestamp, "Milestone period not passed.");
        require(milestoneIndex < trafficMilestones.length, "Invalid milestone index.");
        
        if (actualTraffic < trafficThresholds[milestoneIndex]) {
            trafficAchievementStatus[milestoneIndex] = false;
            violationDate = block.timestamp;
            violationDetails = "Traffic milestone not achieved.";
            currentState = State.Violated;
            emit StateTransition(State.Active, State.Violated);
        }
        emit CheckTraffic(milestoneIndex, actualTraffic);
    }

    function shareRevenue(uint256 revenue) public onlyInState(State.Active) onlyEitherParty {
        require(revenue > revenueSharingThreshold, "Revenue does not exceed threshold.");
        
        uint256 extraRevenue = revenue - revenueSharingThreshold;
        uint256 sharedRevenue = (extraRevenue * revenueSharingRate) / 100;
        
        safeTransfer(payable(partyA.wallet), sharedRevenue / 2);
        safeTransfer(payable(partyB.wallet), sharedRevenue / 2);
        
        emit ShareRevenue(revenue);
    }

    function dataUsageCheck(bool _dataUseViolated) public onlyInState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= terminationDate + dataProtectionPeriod, "Outside data protection period.");
        
        if (_dataUseViolated) {
            dataUseViolated = true;
            violationDate = block.timestamp;
            violationDetails = "Unauthorized data usage.";
            currentState = State.Violated;
            emit StateTransition(State.Active, State.Violated);
        }
        emit DataUsageCheck(_dataUseViolated);
    }

    function checkExclusivity() public onlyInState(State.Active) {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!exclusiveRights, "Exclusivity rights not violated.");
        
        violationDate = block.timestamp;
        violationDetails = "Violation of exclusivity rights.";
        currentState = State.Violated;
        emit StateTransition(State.Active, State.Violated);
        emit CheckExclusivity();
    }

    function notifyTermination() public onlyInState(State.Active) onlyEitherParty {
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination period has passed.");
        
        terminationNoticeDate = block.timestamp;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
        emit NotifyTermination();
    }

    function terminateAgreement() public onlyInState(State.Active) {
        require(block.timestamp <= endDate, "Agreement period has ended.");
        require(terminationNoticeDate != 0, "Termination notice not issued.");
        
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
        emit TerminateAgreement();
    }

    function performAudit() public onlyInState(State.Active) onlyEitherParty {
        require(auditable, "Audit not allowed.");
        // Access to necessary records and ensure compliance
        emit PerformAudit();
    }

    function safeTransfer(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Insufficient balance for transfer.");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }
}
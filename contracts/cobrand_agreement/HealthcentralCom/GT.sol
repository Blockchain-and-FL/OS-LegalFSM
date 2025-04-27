// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { draft, active, violated, terminated }

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    State public currentState;
    Party public partyA;
    Party public partyB;
    uint256 public executionDate = 936057600;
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

    modifier onlyEitherParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA.name = "HCI";
        partyB.name = "MLX";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        currentState = State.draft;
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


    function signAgreement() public onlyEitherParty {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit SignAgreement();
    }

    function launchSite(uint256 _siteLaunchDate) public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        siteLaunchDate = _siteLaunchDate;
        emit LaunchSite(siteLaunchDate);
    }

    function checkTraffic(uint256 milestoneIndex, uint256 actualTraffic) public {
        require(currentState == State.active, "Invalid state transition.");
        require(siteLaunchDate + trafficMilestones[milestoneIndex] <= block.timestamp, "Milestone period not passed.");
        require(milestoneIndex < trafficMilestones.length, "Invalid milestone index.");

        if (actualTraffic < trafficThresholds[milestoneIndex]) {
            trafficAchievementStatus[milestoneIndex] = false;
            violationDate = block.timestamp;
            violationDetails = "Traffic milestone not achieved.";
            currentState = State.violated;
            emit StateTransition(State.active, State.violated);
        }
        emit CheckTraffic(milestoneIndex, actualTraffic);
    }

    function shareRevenue(uint256 revenue) public  onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(revenue > revenueSharingThreshold, "Revenue does not exceed threshold.");

        uint256 extraRevenue = revenue - revenueSharingThreshold;
        uint256 sharedRevenue = (extraRevenue * revenueSharingRate) / 100;

        safeTransfer(payable(partyA.wallet), sharedRevenue / 2);
        safeTransfer(payable(partyB.wallet), sharedRevenue / 2);

        emit ShareRevenue(revenue);
    }

    function dataUsageCheck(bool _dataUseViolated) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= terminationDate + dataProtectionPeriod, "Outside data protection period.");

        if (_dataUseViolated) {
            dataUseViolated = true;
            violationDate = block.timestamp;
            violationDetails = "Unauthorized data usage.";
            currentState = State.violated;
            emit StateTransition(State.active, State.violated);
        }
        emit DataUsageCheck(_dataUseViolated);
    }

    function checkExclusivity() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!exclusiveRights, "Exclusivity rights not violated.");

        violationDate = block.timestamp;
        violationDetails = "Violation of exclusivity rights.";
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit CheckExclusivity();
    }

    function notifyTermination() public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination period has passed.");

        terminationNoticeDate = block.timestamp;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate, "Agreement period has ended.");
        require(terminationNoticeDate != 0, "Termination notice not issued.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit TerminateAgreement();
    }

    function performAudit() public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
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
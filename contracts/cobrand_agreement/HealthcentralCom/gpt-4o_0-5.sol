// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Violated, Terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint public executionDate;
    uint public effectivePeriod;
    string public governingLaw;
    bool public exclusiveRights;
    uint public userDataUseLimit;
    bool public dataUseViolated;

    uint[] public trafficMilestones;
    uint[] public trafficThresholds;
    bool[] public trafficAchievementStatus;
    uint public siteLaunchDate;
    uint public revenueSharingThreshold;
    uint public revenueSharingRate;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    string public violationDetails;
    uint public violationDate;
    bool public isTerminated;
    uint public dataProtectionPeriod;
    bool public transferStatus;
    bool public auditable;

    event StateTransition(State from, State to);
    event SignAgreement();
    event LaunchSite();
    event CheckTraffic();
    event ShareRevenue();
    event DataUsageCheck();
    event CheckExclusivity();
    event NotifyTermination();
    event TerminateAgreement();
    event PerformAudit();

    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA = Party("HCI", _partyAWallet, false);
        partyB = Party("MLX", _partyBWallet, false);
        executionDate = 936057600; // 1999-09-01 in Unix timestamp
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
        currentState = State.Draft;
    }

    function signAgreement() public {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        } else {
            revert("Unauthorized party.");
        }
        if (partyA.signed && partyB.signed) {
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit SignAgreement();
    }

    function launchSite(uint _siteLaunchDate) public {
        require(currentState == State.Active, "Invalid state transition.");
        siteLaunchDate = _siteLaunchDate;
        emit LaunchSite();
    }

    function checkTraffic(uint milestoneIndex, uint actualTraffic) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > siteLaunchDate + trafficMilestones[milestoneIndex], "Milestone not reached yet.");
        require(milestoneIndex < trafficMilestones.length, "Invalid milestone index.");

        if (actualTraffic < trafficThresholds[milestoneIndex]) {
            trafficAchievementStatus[milestoneIndex] = false;
            violationDate = block.timestamp;
            violationDetails = "Traffic milestone not achieved.";
            currentState = State.Violated;
            emit StateTransition(State.Active, State.Violated);
        }
        emit CheckTraffic();
    }

    function shareRevenue(uint revenue) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(revenue > revenueSharingThreshold, "Revenue below threshold.");

        uint extraRevenue = revenue - revenueSharingThreshold;
        uint sharedRevenue = (extraRevenue * revenueSharingRate) / 100;
        safeTransfer(partyA.wallet, sharedRevenue / 2);
        safeTransfer(partyB.wallet, sharedRevenue / 2);

        emit ShareRevenue();
    }

    function dataUsageCheck(bool _dataUseViolated) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= terminationDate + dataProtectionPeriod, "Data protection period passed.");

        if (_dataUseViolated) {
            violationDate = block.timestamp;
            violationDetails = "Unauthorized data usage.";
            currentState = State.Violated;
            emit StateTransition(State.Active, State.Violated);
        }
        emit DataUsageCheck();
    }

    function checkExclusivity() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!exclusiveRights, "Exclusivity rights not violated.");

        violationDate = block.timestamp;
        violationDetails = "Violation of exclusivity rights.";
        currentState = State.Violated;
        emit StateTransition(State.Active, State.Violated);
        emit CheckExclusivity();
    }

    function notifyTermination() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= executionDate + effectivePeriod - terminationNoticePeriod, "Termination notice period passed.");

        terminationNoticeDate = block.timestamp;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= executionDate + effectivePeriod, "Agreement period has ended.");
        require(terminationNoticeDate != 0, "Termination notice not given.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
        emit TerminateAgreement();
    }

    function performAudit() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(auditable, "Audit not allowed.");

        // Allow access to necessary records
        // Ensure compliance with terms
        emit PerformAudit();
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        require(address(this).balance >= amount, "Insufficient balance.");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }

    receive() external payable {}
}
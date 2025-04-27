pragma solidity ^0.8.0;

contract HCI_MLX_Agreement {
    enum State { draft, active, violated, terminated }
    enum Party { partyA, partyB }

    address payable public partyA;
    address payable public partyB;

    bool public partyASigned;
    bool public partyBSigned;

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
    bool public isTerminated;
    uint public dataProtectionPeriod;
    bool public transferStatus;
    bool public auditable;

    uint public endDate;

    event sign_agreement();
    event launch_site(uint siteLaunchDate);
    event check_traffic(uint milestoneIndex, uint actualTraffic);
    event share_revenue(uint revenue);
    event data_usage_check(bool dataUseViolated);
    event check_exclusivity();
    event notify_termination();
    event terminate_agreement();
    event perform_audit();
    event StateTransition(State, State);

    constructor() {
        partyA = payable(address(0));
        partyB = payable(address(0));
        executionDate = uint(keccak256(abi.encodePacked("1999-09-01")));
        effectivePeriod = 2 * 365 days;
        governingLaw = "Ontario, Canada";
        exclusiveRights = true;
        userDataUseLimit = 6 * 30 days;
        dataUseViolated = false;
        trafficMilestones = [uint(90 days), uint(180 days), uint(365 days)];
        trafficThresholds = [uint(10000), uint(20000), uint(50000)];
        trafficAchievementStatus = [true, true, true];
        siteLaunchDate = uint(0);
        revenueSharingThreshold = uint(100000);
        revenueSharingRate = 50;
        terminationNoticePeriod = uint(30 days);
        terminationNoticeDate = uint(0);
        terminationDate = uint(0);
        violationDetails = "";
        isTerminated = false;
        dataProtectionPeriod = 6 * 30 days;
        transferStatus = false;
        auditable = true;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            endDate = executionDate + effectivePeriod;
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function launchSite(uint _siteLaunchDate) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        siteLaunchDate = _siteLaunchDate;
        emit launch_site(_siteLaunchDate);
    }

    function checkTraffic(uint _milestoneIndex, uint _actualTraffic) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= siteLaunchDate + trafficMilestones[_milestoneIndex], "Traffic check before milestone.");
        require(_milestoneIndex < trafficMilestones.length, "Invalid milestone index.");
        if (_actualTraffic < trafficThresholds[_milestoneIndex]) {
            trafficAchievementStatus[_milestoneIndex] = false;
            violationDate = block.timestamp;
            violationDetails = "Traffic milestone not achieved.";
            currentState = State.violated;
        }
        emit check_traffic(_milestoneIndex, _actualTraffic);
        emit StateTransition(State.active, State.violated);
    }

    function shareRevenue(uint _revenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(_revenue > revenueSharingThreshold, "Revenue sharing threshold not met.");
        uint extraRevenue = _revenue - revenueSharingThreshold;
        uint sharedRevenue = extraRevenue * revenueSharingRate / 100;
        safeTransfer(payable(partyA), sharedRevenue / 2);
        safeTransfer(payable(partyB), sharedRevenue / 2);
        emit share_revenue(_revenue);
    }

    function dataUsageCheck(bool _dataUseViolated) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= terminationDate + dataProtectionPeriod, "Data usage check after termination date.");
        if (_dataUseViolated) {
            violationDate = block.timestamp;
            violationDetails = "Unauthorized data usage.";
            currentState = State.violated;
        }
        emit data_usage_check(_dataUseViolated);
        emit StateTransition(State.active, State.violated);
    }

    function checkExclusivity() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(!exclusiveRights, "Exclusivity rights not violated.");
        violationDate = block.timestamp;
        violationDetails = "Violation of exclusivity rights.";
        currentState = State.violated;
        emit check_exclusivity();
        emit StateTransition(State.active, State.violated);
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice after deadline.");
        terminationNoticeDate = block.timestamp;
        currentState = State.terminated;
        emit notify_termination();
        emit StateTransition(State.active, State.terminated);
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate, "Termination after end date.");
        require(terminationNoticeDate != uint(0), "Termination notice not sent.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function performAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(auditable, "Audit not allowed.");
        // Allow access to necessary records and ensure compliance with terms
        emit perform_audit();
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

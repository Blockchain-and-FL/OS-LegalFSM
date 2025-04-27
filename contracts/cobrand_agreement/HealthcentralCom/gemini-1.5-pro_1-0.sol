pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, violated, terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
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


    event StateTransition(State from, State to);
    event sign_agreement();
    event launch_site();
    event check_traffic();
    event share_revenue();
    event data_usage_check();
    event check_exclusivity();
    event notify_termination();
    event terminate_agreement();
    event perform_audit();
    event make_payment();


    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA.name = "HCI";
        partyB.name = "MLX";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        executionDate = 19990901; // YYYYMMDD representation
        effectivePeriod = 2 * 365 days;
        governingLaw = "Ontario, Canada";
        exclusiveRights = true;
        userDataUseLimit = 6 * 30 days;

        trafficMilestones = [90 days, 180 days, 365 days];
        trafficThresholds = [10000, 20000, 50000];
        trafficAchievementStatus = [true, true, true];
        revenueSharingThreshold = 100000;
        revenueSharingRate = 50; // Percentage
        terminationNoticePeriod = 30 days;
        dataProtectionPeriod = 6 * 30 days;
        auditable = true;

        currentState = State.draft;
    }

    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }


    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod; // Assuming executionDate is a timestamp
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();

    }

    function launchSite(uint256 _siteLaunchDate) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        siteLaunchDate = _siteLaunchDate;
        emit launch_site();
    }

    function checkTraffic(uint256 _milestoneIndex, uint256 _actualTraffic) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp >= siteLaunchDate + trafficMilestones[_milestoneIndex], "Milestone not reached.");
        require(_milestoneIndex < trafficMilestones.length, "Invalid milestone index.");

        if (_actualTraffic < trafficThresholds[_milestoneIndex]) {
            trafficAchievementStatus[_milestoneIndex] = false;
            violationDate = block.timestamp;
            violationDetails = "Traffic milestone not achieved.";
            currentState = State.violated;
            emit StateTransition(State.active, State.violated);
        }
        emit check_traffic();
    }


    function shareRevenue(uint256 _revenue) public {
         require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(_revenue > revenueSharingThreshold, "Revenue below threshold.");
        uint256 extraRevenue = _revenue - revenueSharingThreshold;
        uint256 sharedRevenue = (extraRevenue * revenueSharingRate) / 100;
        safeTransfer(partyA.wallet, sharedRevenue / 2);
        safeTransfer(partyB.wallet, sharedRevenue / 2);

        emit share_revenue();
    }


    function dataUsageCheck(bool _dataUseViolated) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= terminationDate + dataProtectionPeriod, "Outside data protection period.");

        if (_dataUseViolated) {
            violationDate = block.timestamp;
            violationDetails = "Unauthorized data usage.";
            currentState = State.violated;
            emit StateTransition(State.active, State.violated);
        }

        emit data_usage_check();
    }

     function checkExclusivity() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!exclusiveRights, "Exclusivity rights are still valid");

        violationDate = block.timestamp;
        violationDetails = "Violation of exclusivity rights.";
         currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit check_exclusivity();

    }


    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Too late for termination notice.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate, "Agreement period already ended.");
        require(terminationNoticeDate != 0, "Termination notice not given.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit terminate_agreement();
    }


    function performAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(auditable, "Agreement is not auditable.");
        // In a real scenario, this function would grant access to records
        // and trigger compliance checks.

        emit perform_audit();
    }

}
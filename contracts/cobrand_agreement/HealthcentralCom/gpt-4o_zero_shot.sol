// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract TrafficContract {
    string public partyAName = "HCI";
    string public partyBName = "MLX";
    bool public partyASigned = false;
    bool public partyBSigned = false;
    uint256 public executionDate = 936144000;  // Corresponds to "1999-09-01"
    uint256 public effectivePeriod = 2 * 365 days;
    string public governingLaw = "Ontario, Canada";
    bool public exclusiveRights = true;
    uint256 public userDataUseLimit = 6 * 30 days;
    bool public dataUseViolated = false;
    uint256[3] public trafficMilestones = [90 days, 180 days, 365 days];
    uint256[3] public trafficThresholds = [10000, 20000, 50000];
    bool[3] public trafficAchievementStatus = [true, true, true];
    uint256 public siteLaunchDate;
    uint256 public revenueSharingThreshold = 100000;
    uint256 public revenueSharingRate = 50;
    uint256 public terminationNoticePeriod = 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    string public violationDetails = "";
    uint256 public violationDate;
    bool public isTerminated = false;
    uint256 public dataProtectionPeriod = 6 * 30 days;
    bool public transferStatus = false;
    bool public auditable = true;
    uint256 public endDate;

    enum State { Draft, Active, Violated, Terminated }
    State public currentState = State.Draft;

    event AgreementSigned(string partyName);
    event SiteLaunched(uint256 launchDate);
    event TrafficChecked(uint256 milestoneIndex, uint256 actualTraffic, bool success);
    event RevenueShared(uint256 sharedRevenue);
    event DataUsageChecked(bool dataUseViolated);
    event ExclusivityChecked(bool success);
    event TerminationNotified();
    event AgreementTerminated();
    event AuditPerformed();

    modifier onlyPartyA() {
        require(msg.sender == address(this) /* Replace with party A's address */, "Only HCI can execute this.");
        _;
    }
    
    modifier onlyPartyB() {
        require(msg.sender == address(this) /* Replace with party B's address */, "Only MLX can execute this.");
        _;
    }
    
    modifier eitherParty() {
        require(msg.sender == address(this) /* Replace with either party's address */, "Only either party can execute this.");
        _;
    }

    function signAgreement() public eitherParty {
        require(currentState == State.Draft, "Agreement is not in draft state.");
        
        if (keccak256(abi.encodePacked(partyAName)) == keccak256(abi.encodePacked("HCI"))) {
            partyASigned = true;
        }
        
        if (keccak256(abi.encodePacked(partyBName)) == keccak256(abi.encodePacked("MLX"))) {
            partyBSigned = true;
        }
        
        if (partyASigned && partyBSigned) {
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
        }
        
        emit AgreementSigned(msg.sender == address(this) ? partyAName : partyBName);
    }

    function launchSite(uint256 _siteLaunchDate) public eitherParty {
        require(currentState == State.Active, "Agreement is not active.");
        siteLaunchDate = _siteLaunchDate;
        emit SiteLaunched(siteLaunchDate);
    }

    function checkTraffic(uint256 milestoneIndex, uint256 actualTraffic) public eitherParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp > siteLaunchDate + trafficMilestones[milestoneIndex], "Milestone not reached.");
        require(milestoneIndex < 3, "Invalid milestone index.");

        if (actualTraffic < trafficThresholds[milestoneIndex]) {
            trafficAchievementStatus[milestoneIndex] = false;
            violationDate = block.timestamp;
            violationDetails = "Traffic milestone not achieved.";
            currentState = State.Violated;
        }

        emit TrafficChecked(milestoneIndex, actualTraffic, trafficAchievementStatus[milestoneIndex]);
    }

    function shareRevenue(uint256 revenue) public eitherParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(revenue > revenueSharingThreshold, "Revenue below threshold.");

        uint256 extraRevenue = revenue - revenueSharingThreshold;
        uint256 sharedRevenue = (extraRevenue * revenueSharingRate) / 100;
        // Assuming transfer to partyA and partyB
        // payable(address(partyA)).transfer(sharedRevenue / 2);
        // payable(address(partyB)).transfer(sharedRevenue / 2);

        emit RevenueShared(sharedRevenue);
    }

    function checkDataUsage(bool _dataUseViolated) public onlyPartyB {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp - terminationDate <= dataProtectionPeriod, "Outside data protection period.");

        if (_dataUseViolated) {
            violationDate = block.timestamp;
            violationDetails = "Unauthorized data usage.";
            currentState = State.Violated;
        }

        emit DataUsageChecked(_dataUseViolated);
    }

    function checkExclusivity() public onlyPartyA {
        require(currentState == State.Active, "Agreement is not active.");
        require(!exclusiveRights, "Exclusivity rights are still in place.");

        violationDate = block.timestamp;
        violationDetails = "Violation of exclusivity rights.";
        currentState = State.Violated;

        emit ExclusivityChecked(!exclusiveRights);
    }

    function notifyTermination() public eitherParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Termination notice period has passed.");
        
        terminationNoticeDate = block.timestamp;
        currentState = State.Terminated;

        emit TerminationNotified();
    }

    function terminateAgreement() public eitherParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp < endDate, "Agreement period already ended.");
        require(terminationNoticeDate != 0, "Termination notice not provided.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;

        emit AgreementTerminated();
    }

    function performAudit() public eitherParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(auditable, "Audit not allowed.");

        // Logic to allow access to records
        // ...

        emit AuditPerformed();
    }
}
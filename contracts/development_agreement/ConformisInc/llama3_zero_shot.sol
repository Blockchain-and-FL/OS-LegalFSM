pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    uint private executionDate;
    uint private endDate;
    string[] private milestones;
    bool[] private milestoneCompletion;
    bool private jointIPOwnership;
    bool private backgroundIPTransfer;
    uint private terminationNoticePeriod;
    uint private terminationNoticeDate;
    uint private terminationDate;
    bool private isTerminated;
    bool private confidentialityBreach;
    bool private representationsValid;
    bool private warrantyValid;
    uint private violateDate;

    // Events
    event SignAgreement(address indexed party);
    event CompleteMilestone(uint indexed milestoneIndex);
    event NotifyTermination();
    event TerminateAgreement();
    event AssignBackgroundIP();
    event ConfidentialityBreach();
    event BreachOfWarranty();

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only Party A can call this function");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only Party B can call this function");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only either Party A or Party B can call this function");
        _;
    }

    // Constructor
    constructor() {
        partyA = address(0); // Initialize with a default value, update with actual value
        partyB = address(0); // Initialize with a default value, update with actual value
        milestones = ["Milestone #1", "Milestone #2", "Milestone #3"];
        milestoneCompletion = [false, false, false];
        terminationNoticePeriod = 30 days;
        representationsValid = true;
        warrantyValid = true;
    }

    // State transitions
    function signAgreement() public onlyEitherParty {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            for (uint i = 0; i < milestones.length; i++) {
                milestoneCompletion[i] = false;
            }
        }
        emit SignAgreement(msg.sender);
    }

    function completeMilestone(uint milestoneIndex) public onlyEitherParty {
        require(milestoneIndex < milestones.length, "Invalid milestone index");
        require(!milestoneCompletion[milestoneIndex], "Milestone already completed");
        milestoneCompletion[milestoneIndex] = true;
        emit CompleteMilestone(milestoneIndex);
    }

    function notifyTermination() public onlyEitherParty {
        require(!isTerminated, "Agreement already terminated");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public onlyEitherParty {
        require(terminationNoticeDate != 0, "Termination notice not sent");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit TerminateAgreement();
    }

    function assignBackgroundIP() public onlyPartyB {
        require(allMilestonesCompleted(), "Not all milestones completed");
        backgroundIPTransfer = true;
        jointIPOwnership = true;
        emit AssignBackgroundIP();
    }

    function confidentialBreach(bool breach1) public onlyEitherParty {
        require(breach1, "No breach occurred");
        confidentialityBreach = true;
        violateDate = block.timestamp;
        emit ConfidentialityBreach();
    }

    function breachOfWarranty(bool representationsValid_, bool warrantyValid_) public onlyEitherParty {
        require(!representationsValid_ || !warrantyValid_, "No breach occurred");
        representationsValid = false;
        warrantyValid = false;
        violateDate = block.timestamp;
        emit BreachOfWarranty();
    }

    // Helper functions
    function allMilestonesCompleted() internal view returns (bool) {
        for (uint i = 0; i < milestones.length; i++) {
            if (!milestoneCompletion[i]) {
                return false;
            }
        }
        return true;
    }
}

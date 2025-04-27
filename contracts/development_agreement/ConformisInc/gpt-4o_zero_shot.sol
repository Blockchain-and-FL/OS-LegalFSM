// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    // Parties involved in the contract
    string public constant partyA = "Howmedica Osteonics Corp.";
    string public constant partyB = "Conformis, Inc.";
    bool public partyASigned = false;
    bool public partyBSigned = false;

    // Contract timeline
    uint256 public executionDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;

    // Contract state
    bool public isTerminated = false;
    bool public confidentialityBreach = false;
    bool public representationsValid = true;
    bool public warrantyValid = true;

    // Milestones
    string[] public milestones = ["Milestone #1", "Milestone #2", "Milestone #3"];
    bool[] public milestoneCompletion = [false, false, false];

    // Intellectual Property
    bool public jointIPOwnership = false;
    bool public backgroundIPTransfer = false;

    // Constants
    uint256 public constant terminationNoticePeriod = 30 days;

    enum State { Draft, Active, Terminated, Violated }
    State public state = State.Draft;

    // Events
    event AgreementSigned(address indexed by, uint256 timestamp);
    event MilestoneCompleted(uint256 indexed milestoneIndex, uint256 timestamp);
    event TerminationNotified(uint256 timestamp);
    event AgreementTerminated(uint256 timestamp);
    event BackgroundIPAssigned(uint256 timestamp);
    event ConfidentialityBreachRecorded(uint256 timestamp);
    event WarrantyBreachRecorded(uint256 timestamp);

    // Modifiers
    modifier onlyOnState(State _state) {
        require(state == _state, "Invalid state for this action");
        _;
    }

    // Functions for transitions and actions

    function signAgreement() external onlyOnState(State.Draft) {
        require(msg.sender == tx.origin, "Contracts not allowed");

        if (keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyA))) {
            partyASigned = true;
        } else if (keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyB))) {
            partyBSigned = true;
        }

        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            state = State.Active;
            emit AgreementSigned(msg.sender, block.timestamp);
        }
    }

    function completeMilestone(uint256 milestoneIndex) external onlyOnState(State.Active) {
        require(milestoneIndex < milestones.length, "Invalid milestone index");
        require(!milestoneCompletion[milestoneIndex], "Milestone already completed");

        milestoneCompletion[milestoneIndex] = true;
        emit MilestoneCompleted(milestoneIndex, block.timestamp);
    }

    function notifyTermination() external onlyOnState(State.Active) {
        require(!isTerminated, "Already terminated");

        terminationNoticeDate = block.timestamp;
        emit TerminationNotified(block.timestamp);
    }

    function terminateAgreement() external onlyOnState(State.Active) {
        require(terminationNoticeDate != 0, "Termination notice not provided");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination period not met");

        terminationDate = block.timestamp;
        isTerminated = true;
        state = State.Terminated;
        emit AgreementTerminated(block.timestamp);
    }

    function assignBackgroundIP() external onlyOnState(State.Active) {
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyB)), "Not authorized");
        require(allMilestonesCompleted(), "Not all milestones completed");

        backgroundIPTransfer = true;
        jointIPOwnership = true;
        emit BackgroundIPAssigned(block.timestamp);
    }

    function confidentialBreach(bool breach) external onlyOnState(State.Active) {
        require(breach, "No breach specified");

        confidentialityBreach = true;
        state = State.Violated;
        emit ConfidentialityBreachRecorded(block.timestamp);
    }

    function breachOfWarranty(bool _representationsValid, bool _warrantyValid) external onlyOnState(State.Active) {
        require(!_representationsValid || !_warrantyValid, "No breach specified");

        representationsValid = false;
        warrantyValid = false;
        state = State.Violated;
        emit WarrantyBreachRecorded(block.timestamp);
    }

    // Helper function to check if all milestones are completed
    function allMilestonesCompleted() internal view returns (bool) {
        for (uint256 i = 0; i < milestoneCompletion.length; i++) {
            if (!milestoneCompletion[i]) {
                return false;
            }
        }
        return true;
    }
}
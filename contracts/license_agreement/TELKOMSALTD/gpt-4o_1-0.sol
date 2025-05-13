// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {

    enum State { Draft, Active, Violated, Terminated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA = Party("SAP AFRICA", 0xAbcdef...12345, false);
    Party public partyB = Party("TELKOM", 0x12345...Abcdef, false);

    uint256 public signDate;
    uint256 public executionDate = 1680288000; // 2013-03-31
    uint256 public terminationNoticePeriod = 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated = false;
    uint256 public procurementPercentage = 0;
    bool public sourceCodeAccess = false;
    uint256 public sourceCodeAccessDate;
    uint256 public stopMaintainNoticeDate;
    string public violationDetails;
    uint256 public violationDate;
    bool public isViolated = false;
    uint256 public revenueSharePercentage = 10;
    bool public maintenanceStatus = true;

    event sign_agreement();
    event StateTransition(State oldState, State newState);

    modifier inState(State state) {
        require(currentState == state, "Invalid state transition.");
        _;
    }

    modifier onlyParty(address actor) {
        require(msg.sender == actor, "Unauthorized party.");
        _;
    }
    
    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public inState(State.Draft) {
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        } else {
            revert("Unauthorized party.");
        }

        if (partyA.signed && partyB.signed) {
            signDate = block.timestamp;
            currentState = State.Active;
            emit sign_agreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function calculateRevenueShare(uint256 totalGrossRevenue, uint256 inputProcurementPercentage) public inState(State.Active) onlyParty(partyB.wallet) payable {
        procurementPercentage = inputProcurementPercentage;
        if (procurementPercentage >= 60 && procurementPercentage <= 79) {
            revenueSharePercentage = 9;
        } else if (procurementPercentage >= 80) {
            revenueSharePercentage = 8;
        }
        uint256 revenueShareFee = totalGrossRevenue * revenueSharePercentage / 100;
        payable(partyA.wallet).transfer(revenueShareFee);
    }

    function notifyTerminateMaintenance() public inState(State.Active) onlyParty(partyB.wallet) {
        require(stopMaintainNoticeDate == 0, "Maintenance notice already given.");
        stopMaintainNoticeDate = block.timestamp;
    }

    function terminateMaintenance() public inState(State.Active) onlyParty(partyB.wallet) {
        require(block.timestamp >= stopMaintainNoticeDate + 90 days, "Maintenance termination time not reached.");
        maintenanceStatus = false;
    }

    function licenseViolation(string memory violationType) public inState(State.Active) {
        require(compareStrings(violationType, "source_code_disclosure") || compareStrings(violationType, "unauthorized_copy"), "Invalid violation type.");
        violationDetails = violationType;
        violationDate = block.timestamp;
        isViolated = true;
        currentState = State.Violated;
        emit StateTransition(State.Active, State.Violated);
    }

    function notifyTermination() public inState(State.Active) onlyParty(partyB.wallet) {
        terminationNoticeDate = block.timestamp;
    }

    function terminateAgreement() public inState(State.Active) {
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination period not reached.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
    }

    function autoTerminateAgreement(bool isBankrupt) public inState(State.Active) {
        require(isBankrupt, "Bankruptcy condition not met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
    }

    function requestSourceCodeAccess() public inState(State.Active) onlyParty(partyB.wallet) {
        sourceCodeAccess = true;
        sourceCodeAccessDate = block.timestamp;
    }

    function unauthorizedUse(bool unauthorizedUsage) public inState(State.Active) onlyParty(partyB.wallet) {
        require(unauthorizedUsage, "Unauthorized usage not confirmed.");
        violationDate = block.timestamp;
        violationDetails = "Unauthorized use of SOFTWARE or Source Code";
        isViolated = true;
        currentState = State.Violated;
        emit StateTransition(State.Active, State.Violated);
    }

    function compareStrings(string memory a, string memory b) internal pure returns (bool) {
        return keccak256(abi.encodePacked(a)) == keccak256(abi.encodePacked(b));
    }
}
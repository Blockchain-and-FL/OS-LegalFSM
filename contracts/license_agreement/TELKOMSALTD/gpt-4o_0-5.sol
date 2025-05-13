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

    Party public partyA;
    Party public partyB;

    uint256 public signDate;
    uint256 public executionDate = 1680307200; // "2013-03-31"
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

    event StateTransition(State from, State to);
    event SignAgreement();
    event CalculateRevenueShare(uint256 revenueShareFee);
    event NotifyTerminateMaintenance();
    event TerminateMaintenance();
    event LicenseViolation(string violationType);
    event NotifyTermination();
    event TerminateAgreement();
    event AutoTerminateAgreement();
    event RequestSourceCodeAccess();
    event UnauthorizedUse();

    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party("SAP AFRICA", _partyAWallet, false);
        partyB = Party("TELKOM", _partyBWallet, false);
        currentState = State.Draft;
    }

    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Unauthorized: Only Party A");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized: Only Party B");
        _;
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
            signDate = block.timestamp;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit SignAgreement();
    }

    function calculateRevenueShare(uint256 totalGrossRevenue, uint256 _procurementPercentage) public onlyPartyB payable {
        require(currentState == State.Active, "Invalid state transition.");
        if (_procurementPercentage >= 60 && _procurementPercentage <= 79) {
            revenueSharePercentage = 9;
        } else if (_procurementPercentage >= 80) {
            revenueSharePercentage = 8;
        }
        uint256 revenueShareFee = (totalGrossRevenue * revenueSharePercentage) / 100;
        payable(partyA.wallet).transfer(revenueShareFee);
        emit CalculateRevenueShare(revenueShareFee);
    }

    function notifyTerminateMaintenance() public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(stopMaintainNoticeDate == 0, "Already notified.");
        stopMaintainNoticeDate = block.timestamp;
        emit NotifyTerminateMaintenance();
    }

    function terminateMaintenance() public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp >= stopMaintainNoticeDate + 90 days, "Maintenance termination period not reached.");
        maintenanceStatus = false;
        emit TerminateMaintenance();
    }

    function licenseViolation(string memory violationType) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(
            keccak256(abi.encodePacked(violationType)) == keccak256("source_code_disclosure") ||
            keccak256(abi.encodePacked(violationType)) == keccak256("unauthorized_copy"),
            "Invalid violation type."
        );
        violationDetails = violationType;
        violationDate = block.timestamp;
        isViolated = true;
        currentState = State.Violated;
        emit LicenseViolation(violationType);
        emit StateTransition(State.Active, State.Violated);
    }

    function notifyTermination() public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination period not reached.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function autoTerminateAgreement(bool isBankrupt) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(isBankrupt, "Bankruptcy condition not met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit AutoTerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function requestSourceCodeAccess() public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        sourceCodeAccess = true;
        sourceCodeAccessDate = block.timestamp;
        emit RequestSourceCodeAccess();
    }

    function unauthorizedUse(bool unauthorizedUsage) public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(unauthorizedUsage, "Unauthorized usage condition not met.");
        violationDate = block.timestamp;
        violationDetails = "Unauthorized use of SOFTWARE or Source Code";
        isViolated = true;
        currentState = State.Violated;
        emit UnauthorizedUse();
        emit StateTransition(State.Active, State.Violated);
    }

    receive() external payable {}
}
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {

    enum State { draft, active, violated, terminated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party partyA;
    Party partyB;

    uint256 public terminationNoticePeriod = 30 days;
    uint256 public revenueSharePercentage;
    bool public maintenanceStatus;
    bool public isTerminated;
    bool public isViolated;
    uint256 public procurementPercentage;
    uint256 public signDate;
    uint256 public executionDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public sourceCodeAccessDate;
    uint256 public stopMaintainNoticeDate;
    uint256 public violationDate;
    string public violationDetails;
    bool public sourceCodeAccess;

    event SignAgreement();
    event CalculateRevenueShare(uint256 totalGrossRevenue, uint256 revenueShareFee);
    event NotifyTerminateMaintenance();
    event TerminateMaintenance();
    event LicenseViolation(string violationType);
    event NotifyTermination();
    event TerminateAgreement();
    event AutoTerminateAgreement();
    event RequestSourceCodeAccess();
    event UnauthorizedUse();
    event StateTransition(State from, State to);

    constructor(address _partyA, address _partyB) {
        partyA.name = "SAP AFRICA";
        partyB.name = "TELKOM";
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
        executionDate = 1364774400; // "2013-03-31"
        revenueSharePercentage = 10; // 10%
        maintenanceStatus = true;
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        }
        if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            signDate = block.timestamp;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit SignAgreement();
    }

    function calculateRevenueShare(uint256 totalGrossRevenue, uint256 _procurementPercentage) public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        procurementPercentage = _procurementPercentage;
        if (procurementPercentage >= 60 && procurementPercentage <= 79) {
            revenueSharePercentage = 9;
        }
        if (procurementPercentage >= 80) {
            revenueSharePercentage = 8;
        }
        uint256 revenueShareFee = (totalGrossRevenue * revenueSharePercentage) / 100;
        transferTo(payable(partyA.wallet), revenueShareFee);
        emit CalculateRevenueShare(totalGrossRevenue, revenueShareFee);
    }

    function notifyTerminateMaintenance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(stopMaintainNoticeDate == 0, "Stop maintain notice date already set.");
        stopMaintainNoticeDate = block.timestamp;
        emit NotifyTerminateMaintenance();
    }

    function terminateMaintenance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(stopMaintainNoticeDate != 0 && block.timestamp >= stopMaintainNoticeDate + 90 days, "Cannot terminate maintenance yet.");
        maintenanceStatus = false;
        emit TerminateMaintenance();
    }

    function licenseViolation(string memory violationType) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(keccak256(abi.encodePacked(violationType)) == keccak256("source_code_disclosure") || keccak256(abi.encodePacked(violationType)) == keccak256("unauthorized_copy"), "Invalid violation type.");
        violationDetails = violationType;
        violationDate = block.timestamp;
        isViolated = true;
        currentState = State.violated;
        emit LicenseViolation(violationType);
        emit StateTransition(State.active, State.violated);
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0 && block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Cannot terminate agreement yet.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit TerminateAgreement();
        emit StateTransition(State.active, State.terminated);
    }

    function autoTerminateAgreement(bool isBankrupt) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(isBankrupt, "Party is not bankrupt.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit AutoTerminateAgreement();
        emit StateTransition(State.active, State.terminated);
    }

    function requestSourceCodeAccess() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        sourceCodeAccess = true;
        sourceCodeAccessDate = block.timestamp;
        emit RequestSourceCodeAccess();
    }

    function unauthorizedUse(bool unauthorizedUsage) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(unauthorizedUsage, "No unauthorized usage detected.");
        violationDate = block.timestamp;
        violationDetails = "Unauthorized use of SOFTWARE or Source Code";
        isViolated = true;
        currentState = State.violated;
        emit UnauthorizedUse();
        emit StateTransition(State.active, State.violated);
    }

    function transferTo(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Insufficient balance for transfer.");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }

}

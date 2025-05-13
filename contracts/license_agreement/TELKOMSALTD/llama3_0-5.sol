pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated, completed }
    State public currentState;

    address public partyA;
    address public partyB;

    string public partyAName;
    string public partyBName;

    bool public partyASigned;
    bool public partyBSigned;

    uint public signDate;
    uint public executionDate;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;

    uint public procurementPercentage;
    bool public sourceCodeAccess;
    uint public sourceCodeAccessDate;
    uint public stopMaintainNoticeDate;
    string public violationDetails;
    uint public violationDate;
    bool public isViolated;

    uint public revenueSharePercentage;
    bool public maintenanceStatus;

    constructor() {
        partyAName = "SAP AFRICA";
        partyBName = "TELKOM";
        partyASigned = false;
        partyBSigned = false;
        signDate = 0;
        executionDate = 1364736000; // 2013-03-31
        terminationNoticePeriod = 30 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        isTerminated = false;
        procurementPercentage = 0;
        sourceCodeAccess = false;
        sourceCodeAccessDate = 0;
        stopMaintainNoticeDate = 0;
        violationDetails = "";
        violationDate = 0;
        isViolated = false;
        revenueSharePercentage = 10;
        maintenanceStatus = true;
        currentState = State.draft;
    }

    event SignAgreement();
    event CalculateRevenueShare();
    event NotifyTerminateMaintenance();
    event TerminateMaintenance();
    event LicenseViolation();
    event NotifyTermination();
    event TerminateAgreement();
    event AutoTerminateAgreement();
    event RequestSourceCodeAccess();
    event UnauthorizedUse();
    event StateTransition(State, State);

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            signDate = block.timestamp;
        }
        currentState = State.active;
        emit SignAgreement();
        emit StateTransition(State.draft, State.active);
    }

    function calculateRevenueShare(uint totalGrossRevenue, uint procurementPercentage) public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        if (procurementPercentage >= 60 && procurementPercentage <= 79) {
            revenueSharePercentage = 9;
        } else if (procurementPercentage >= 80) {
            revenueSharePercentage = 8;
        }
        uint revenueShareFee = totalGrossRevenue * revenueSharePercentage / 100;
        transferTo(payable(partyA), revenueShareFee);
        emit CalculateRevenueShare();
    }

    function notifyTerminateMaintenance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(stopMaintainNoticeDate == 0, "Stop maintain notice already sent.");
        stopMaintainNoticeDate = block.timestamp;
        emit NotifyTerminateMaintenance();
    }

    function terminateMaintenance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= stopMaintainNoticeDate + 3 months, "Termination notice period not met.");
        maintenanceStatus = false;
        emit TerminateMaintenance();
    }

    function licenseViolation(string memory violationType) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(keccak256(abi.encodePacked(violationType)) == keccak256(abi.encodePacked("source_code_disclosure")) || keccak256(abi.encodePacked(violationType)) == keccak256(abi.encodePacked("unauthorized_copy")), "Invalid violation type.");
        violationDetails = violationType;
        violationDate = block.timestamp;
        isViolated = true;
        currentState = State.violated;
        emit LicenseViolation();
        emit StateTransition(State.active, State.violated);
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination notice period not met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit TerminateAgreement();
        emit StateTransition(State.active, State.terminated);
    }

    function autoTerminateAgreement(bool isBankrupt) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(isBankrupt, "Party is not bankrupt.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit AutoTerminateAgreement();
        emit StateTransition(State.active, State.terminated);
    }

    function requestSourceCodeAccess() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        sourceCodeAccess = true;
        sourceCodeAccessDate = block.timestamp;
        emit RequestSourceCodeAccess();
    }

    function unauthorizedUse(bool unauthorizedUsage) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(unauthorizedUsage, "No unauthorized usage.");
        violationDate = block.timestamp;
        violationDetails = "Unauthorized use of SOFTWARE or Source Code";
        isViolated = true;
        currentState = State.violated;
        emit UnauthorizedUse();
        emit StateTransition(State.active, State.violated);
    }

    function transferTo(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

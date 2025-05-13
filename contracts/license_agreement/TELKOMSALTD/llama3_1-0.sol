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

    event sign_agreement();
    event calculate_revenue_share();
    event notify_terminate_maintenance();
    event terminate_maintenance();
    event license_violation();
    event notify_termination();
    event terminate_agreement();
    event auto_terminate_agreement();
    event request_source_code_access();
    event unauthorized_use();
    event StateTransition(State from, State to);

    constructor() {
        partyAName = "SAP AFRICA";
        partyBName = "TELKOM";
        partyASigned = false;
        partyBSigned = false;
        signDate = 0;
        executionDate = 1364707200; // 2013-03-31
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

    function signAgreement(bool isPartyA) public {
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
        emit sign_agreement();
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
        emit calculate_revenue_share();
    }

    function notifyTerminateMaintenance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(stopMaintainNoticeDate == 0, "Already notified.");
        stopMaintainNoticeDate = block.timestamp;
        emit notify_terminate_maintenance();
    }

    function terminateMaintenance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(stopMaintainNoticeDate != 0 && block.timestamp >= stopMaintainNoticeDate + 3 months, "Too early to terminate.");
        maintenanceStatus = false;
        emit terminate_maintenance();
    }

    function licenseViolation(string memory violationType) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(keccak256(abi.encodePacked(violationType)) == keccak256(abi.encodePacked("source_code_disclosure")) || keccak256(abi.encodePacked(violationType)) == keccak256(abi.encodePacked("unauthorized_copy")), "Invalid violation type.");
        violationDetails = violationType;
        violationDate = block.timestamp;
        isViolated = true;
        currentState = State.violated;
        emit license_violation();
        emit StateTransition(State.active, State.violated);
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(terminationNoticeDate != 0 && block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Too early to terminate.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function autoTerminateAgreement(bool isBankrupt) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(isBankrupt, "Not bankrupt.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit auto_terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function requestSourceCodeAccess() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        sourceCodeAccess = true;
        sourceCodeAccessDate = block.timestamp;
        emit request_source_code_access();
    }

    function unauthorizedUse(bool unauthorizedUsage) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(unauthorizedUsage, "Not unauthorized.");
        violationDate = block.timestamp;
        violationDetails = "Unauthorized use of SOFTWARE or Source Code";
        isViolated = true;
        currentState = State.violated;
        emit unauthorized_use();
        emit StateTransition(State.active, State.violated);
    }

    function transferTo(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

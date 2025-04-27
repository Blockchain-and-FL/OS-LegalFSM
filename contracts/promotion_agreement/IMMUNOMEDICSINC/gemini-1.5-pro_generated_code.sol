pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, expired, terminated, violated, completed }
    State public currentState;

    address payable public partyA;
    address payable public partyB;
    bool public partyASigned;
    bool public partyBSigned;

    uint256 public execDate;
    uint256 public endDate;
    uint256 public terminationDate;
    uint256 public violationDate;

    bool public competingProd;
    bool public competingApproval;
    bool public isAcquired;
    bool public salesReq;

    uint256 public minSales;
    uint256 public serviceFee;

    uint256 public auditNoticeDate;
    string public auditStatus;

    string public violationDetails;


    event StateTransition(State from, State to);
    event sign_agreement();
    event check_effective_period();
    event check_competing_products();
    event check_employment_restriction();
    event check_safety_records();
    event check_acquisition();
    event check_service_fee();
    event check_sales_activity();
    event check_ip_ownership();
    event perform_audit();


    constructor(address payable _partyA, address payable _partyB, uint256 _execDate, uint256 _endDate, uint256 _minSales) {
        partyA = _partyA;
        partyB = _partyB;
        execDate = _execDate;
        endDate = _endDate;
        minSales = _minSales;
        auditStatus = "inactive";
        currentState = State.draft;
    }


    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }


    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");

        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }

        if (partyASigned && partyBSigned && block.timestamp >= execDate && block.timestamp <= endDate) {
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function checkEffectivePeriod() public {
        require(currentState == State.active, "Invalid state transition.");
        if (block.timestamp > endDate) {
            currentState = State.expired;
            emit StateTransition(State.active, State.expired);
        }
        emit check_effective_period();
    }

    function checkCompetingProducts(bool _competingApproval, bool _competingProd) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");

        if (!_competingApproval && _competingProd) {
            violationDetails = "Marketing of competing product";
            violationDate = block.timestamp;
            currentState = State.violated;
            emit StateTransition(State.active, State.violated);
        }
        emit check_competing_products();
    }

    function checkEmploymentRestriction(bool employeeViolation) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");

        if (employeeViolation) {
            violationDetails = "Employment solicitation violation";
            violationDate = block.timestamp;
            currentState = State.violated;
            emit StateTransition(State.active, State.violated);
        }
        emit check_employment_restriction();
    }

    function checkSafetyRecords(bool safetyRecordsDestroyed) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");

        if (safetyRecordsDestroyed) {
            violationDetails = "Failure to notify before record destruction";
            violationDate = block.timestamp;
            currentState = State.violated;
             emit StateTransition(State.active, State.violated);
        }

        emit check_safety_records();
    }


    function checkAcquisition(bool _isAcquired, bool _salesReq) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");

        if (_isAcquired && _salesReq) {
            terminationDate = block.timestamp;
            currentState = State.terminated;
            emit StateTransition(State.active, State.terminated);
        }
        emit check_acquisition();
    }


    function checkServiceFee(uint256 netSalesQuarterly, uint256 baselineSales) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
         if (netSalesQuarterly > baselineSales) {
            serviceFee = netSalesQuarterly - baselineSales; // Example calculation. Replace with your actual logic.
            safeTransfer(partyB, serviceFee);
        }
        emit check_service_fee();
    }


    function checkSalesActivity(uint256 salesAchieved, uint256 minSalesRequired) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");

        if (salesAchieved < minSalesRequired) {
            terminationDate = block.timestamp;
            currentState = State.terminated;
            emit StateTransition(State.active, State.terminated);
        }
        emit check_sales_activity();

    }


    function checkIpOwnership(bool ipOwnershipClaimed) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");

        if (ipOwnershipClaimed) {
            violationDetails = "IP ownership violation";
            violationDate = block.timestamp;
            currentState = State.violated;
            emit StateTransition(State.active, State.violated);
        }
        emit check_ip_ownership();

    }


    function performAudit(bool auditRequest) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");

        if (auditRequest) {
            auditStatus = "completed";
        }
        emit perform_audit();
    }
}
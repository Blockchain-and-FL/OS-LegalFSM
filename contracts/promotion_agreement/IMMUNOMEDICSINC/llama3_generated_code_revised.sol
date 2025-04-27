pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, expired, violated, terminated }
    State public currentState;

    address public partyA;
    address public partyB;

    bool public partyASigned;
    bool public partyBSigned;

    uint public execDate;
    uint public endDate;
    uint public terminationDate;
    uint public violationDate;

    bool public competingProd;
    bool public competingApproval;
    bool public isAcquired;
    bool public salesReq;
    uint public minSales;
    uint public serviceFee;
    uint public netSalesQuarterly;
    uint public baselineSales;
    uint public salesAchieved;
    uint public minSalesRequired;
    bool public ipOwnershipClaimed;
    bool public auditRequest;
    string public auditStatus;
    string public violationDetails;

    constructor() {
        partyA = payable(0x5B38Da6a701c568545dCfcB03FcB875f56beddC4);
        partyB = payable(0x5B38Da6a701c568545dCfcB03FcB875f56beddC4);
        //partyA = payable(address("Janssen Biotech, Inc."));
        //partyB = payable(address("Immunomedics, Inc."));
        currentState = State.draft;
    }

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
    event StateTransition(State from, State to);

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            if (block.timestamp >= execDate && block.timestamp <= endDate) {
                execDate = block.timestamp;
                endDate = execDate + 3*365 days;
                currentState = State.active;
                emit sign_agreement();
                emit StateTransition(State.draft, State.active);
            }
        }
    }

    function checkEffectivePeriod() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate, "Not yet expired.");
        currentState = State.expired;
        emit check_effective_period();
        emit StateTransition(State.active, State.expired);
    }

    function checkCompetingProducts(bool competingApproval, bool competingProd) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(!competingApproval && competingProd, "Invalid input.");
        violationDetails = "Marketing of competing product";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit check_competing_products();
        emit StateTransition(State.active, State.violated);
    }

    function checkEmploymentRestriction(bool employeeViolation) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(employeeViolation, "Invalid input.");
        violationDetails = "Employment solicitation violation";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit check_employment_restriction();
        emit StateTransition(State.active, State.violated);
    }

    function checkSafetyRecords(bool safetyRecordsDestroyed) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(safetyRecordsDestroyed, "Invalid input.");
        violationDetails = "Failure to notify before record destruction";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit check_safety_records();
        emit StateTransition(State.active, State.violated);
    }

    function checkAcquisition(bool isAcquired, bool salesReq) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(isAcquired && salesReq, "Invalid input.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit check_acquisition();
        emit StateTransition(State.active, State.terminated);
    }

    function checkServiceFee(uint netSalesQuarterly, uint baselineSales) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(netSalesQuarterly > baselineSales, "Invalid input.");
        serviceFee = netSalesQuarterly - baselineSales;
        safeTransfer(payable(partyB), serviceFee);
        emit check_service_fee();
    }

    function checkSalesActivity(uint salesAchieved, uint minSalesRequired) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(salesAchieved < minSalesRequired, "Invalid input.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit check_sales_activity();
        emit StateTransition(State.active, State.terminated);
    }

    function checkIPOwnership(bool ipOwnershipClaimed) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(ipOwnershipClaimed, "Invalid input.");
        violationDetails = "IP ownership violation";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit check_ip_ownership();
        emit StateTransition(State.active, State.violated);
    }

    function performAudit(bool auditRequest) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(auditRequest, "Invalid input.");
        auditStatus = "completed";
        emit perform_audit();
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        recipient.transfer(amount);
    }
}

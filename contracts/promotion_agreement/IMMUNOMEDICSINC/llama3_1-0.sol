pragma solidity ^0.8.0;

contract Agreement {

    // State enum
    enum State { draft, active, expired, violated, terminated }

    // State variables
    State public currentState;
    bool public partyA_signed;
    bool public partyB_signed;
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
    uint public auditNoticeDate;
    string public auditStatus;
    string public violationDetails;

    // Events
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
    event StateTransition(State, State);

    // Mapping of party addresses
    address public partyA_wallet;
    address public partyB_wallet;

    // Constructor
    constructor() {
       partyA_wallet = payable(address("Janssen Biotech, Inc."));
        partyB_wallet = payable(address("Immunomedics, Inc."));
        execDate = block.timestamp + (unixTimeStampFromDate("2019-04-05") - block.timestamp);
        endDate = block.timestamp + (unixTimeStampFromDate("2020-03-31") - block.timestamp);
        currentState = State.draft;
        partyA_signed = false;
        partyB_signed = false;
    }

    // Function to sign agreement
    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA_wallet || msg.sender == partyB_wallet, "Unauthorized party.");
        if (msg.sender == partyA_wallet) {
            partyA_signed = true;
        } else {
            partyB_signed = true;
        }
        if (partyA_signed && partyB_signed) {
            require(block.timestamp >= execDate && block.timestamp <= endDate, "Agreement not in effective period.");
            currentState = State.active;
        }
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    // Function to check effective period
    function checkEffectivePeriod() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate, "Not yet expired.");
        currentState = State.expired;
        emit check_effective_period();
        emit StateTransition(State.active, State.expired);
    }

    // Function to check competing products
    function checkCompetingProducts(bool competingApproval, bool competingProd) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA_wallet, "Unauthorized party.");
        require(!competingApproval && competingProd, "Invalid input.");
        violationDetails = "Marketing of competing product";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit check_competing_products();
        emit StateTransition(State.active, State.violated);
    }

    // Function to check employment restriction
    function checkEmploymentRestriction(bool employeeViolation) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB_wallet, "Unauthorized party.");
        require(employeeViolation, "Invalid input.");
        violationDetails = "Employment solicitation violation";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit check_employment_restriction();
        emit StateTransition(State.active, State.violated);
    }

    // Function to check safety records
    function checkSafetyRecords(bool safetyRecordsDestroyed) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB_wallet, "Unauthorized party.");
        require(safetyRecordsDestroyed, "Invalid input.");
        violationDetails = "Failure to notify before record destruction";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit check_safety_records();
        emit StateTransition(State.active, State.violated);
    }

    // Function to check acquisition
    function checkAcquisition(bool isAcquired, bool salesReq) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA_wallet || msg.sender == partyB_wallet, "Unauthorized party.");
        require(isAcquired && salesReq, "Invalid input.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit check_acquisition();
        emit StateTransition(State.active, State.terminated);
    }

    // Function to check service fee
    function checkServiceFee(uint netSalesQuarterly, uint baselineSales) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA_wallet, "Unauthorized party.");
        require(netSalesQuarterly > baselineSales, "Invalid input.");
        serviceFee = netSalesQuarterly - baselineSales;
        safeTransfer(payable(partyB_wallet), serviceFee);
        emit check_service_fee();
    }

    // Function to check sales activity
    function checkSalesActivity(uint salesAchieved, uint minSalesRequired) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA_wallet, "Unauthorized party.");
        require(salesAchieved < minSalesRequired, "Invalid input.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit check_sales_activity();
        emit StateTransition(State.active, State.terminated);
    }

    // Function to check IP ownership
    function checkIPOwnership(bool ipOwnershipClaimed) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB_wallet, "Unauthorized party.");
        require(ipOwnershipClaimed, "Invalid input.");
        violationDetails = "IP ownership violation";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit check_ip_ownership();
        emit StateTransition(State.active, State.violated);
    }

    // Function to perform audit
    function performAudit(bool auditRequest) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA_wallet, "Unauthorized party.");
        require(auditRequest, "Invalid input.");
        auditStatus = "completed";
        emit perform_audit();
    }

    // Helper function to convert date to unix timestamp
    function unixTimeStampFromDate(string memory timestamp) internal pure returns (uint) {
        return uint(uint256(keccak256(abi.encodePacked(timestamp))) / (1 days));
    }

    // Helper function to safe transfer
    function safeTransfer(address payable recipient, uint amount) internal {
        recipient.transfer(amount);
    }
}

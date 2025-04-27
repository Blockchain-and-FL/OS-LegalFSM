pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, expired, violated, terminated }

    address payable public partyA;
    address payable public partyB;
    bool public partyASigned;
    bool public partyBSigned;
    uint256 public execDate;
    uint256 public endDate;
    uint256 public terminationDate;
    uint256 public violationDate;
    string public violationDetails;
    bool public competingProd;
    bool public competingApproval;
    bool public isAcquired;
    bool public salesReq;
    uint256 public minSales;
    uint256 public serviceFee;
    uint256 public auditNoticeDate;
    string public auditStatus;
    uint256 public netSalesQuarterly;
    uint256 public baselineSales;
    uint256 public salesAchieved;
    uint256 public minSalesRequired;
    bool public ipOwnershipClaimed;
    bool public safetyRecordsDestroyed;
    bool public employeeViolation;
    bool public auditRequest;

    State public currentState;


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


    constructor() {
        partyA = payable(msg.sender); // Assuming deployer is partyA initially
        partyB = payable(address(0)); // Placeholder, to be updated
        partyASigned = false;
        partyBSigned = false;
        execDate = timestampFromString("2019-04-05");
        endDate = timestampFromString("2020-03-31");
        terminationDate = 0;
        violationDate = 0;
        competingProd = false;
        competingApproval = false;
        isAcquired = false;
        salesReq = false;
        minSales = 10000000;
        serviceFee = 0;
        auditNoticeDate = 0;
        auditStatus = "inactive";
        currentState = State.draft;
    }

    function timestampFromString(string memory _dateString) internal pure returns (uint256) {
        // Implementation for converting string to timestamp
        //  This is a placeholder and needs a proper implementation based on the format
        // Example:  "YYYY-MM-DD"
        // You might need to use external libraries for this if the format is complex.
        // For simplicity, this example assumes the year is always 2019 and month is April
        uint256 day = uint256(stringToUint(substring(_dateString, 8, 10)));
        return 1554076800 + (day - 5) * 1 days; // Adjust based on your date format
    }

    function substring(string memory str, uint startIndex, uint endIndex) internal pure returns (string memory) {
        bytes memory strBytes = bytes(str);
        bytes memory result = new bytes(endIndex-startIndex);
        for(uint i = startIndex; i < endIndex; i++) {
            result[i-startIndex] = strBytes[i];
        }
        return string(result);
    }

    function stringToUint(string memory s) internal pure returns (uint result) {
        bytes memory b = bytes(s);
        uint i;
        result = 0;
        for (i = 0; i < b.length; i++) {
            uint c = uint(uint8(b[i]));
            if (c >= 48 && c <= 57) {
                result = result * 10 + (c - 48);
            }
        }
    }


    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

    function setPartyB(address payable _partyB) external {
        require(msg.sender == partyA, "Only Party A can set Party B.");
        partyB = _partyB;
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
        require(block.timestamp > endDate, "Agreement is still active.");

        currentState = State.expired;
        emit check_effective_period();
        emit StateTransition(State.active, State.expired);
    }


    function checkCompetingProducts(bool _competingApproval, bool _competingProd) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(!_competingApproval && _competingProd, "Conditions not met.");

        violationDetails = "Marketing of competing product";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit check_competing_products();
        emit StateTransition(State.active, State.violated);
    }

    function checkEmploymentRestriction(bool _employeeViolation) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(_employeeViolation, "No employee violation.");

        violationDetails = "Employment solicitation violation";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit check_employment_restriction();
        emit StateTransition(State.active, State.violated);
    }

    function checkSafetyRecords(bool _safetyRecordsDestroyed) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(_safetyRecordsDestroyed, "Safety records not destroyed.");

        violationDetails = "Failure to notify before record destruction";
        violationDate = block.timestamp;

        emit check_safety_records(); // No state change, so no StateTransition event
    }

    function checkAcquisition(bool _isAcquired, bool _salesReq) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(_isAcquired && _salesReq, "Conditions not met.");

        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit check_acquisition();
        emit StateTransition(State.active, State.terminated);
    }

    function checkServiceFee(uint256 _netSalesQuarterly, uint256 _baselineSales) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(_netSalesQuarterly > _baselineSales, "Net sales not greater than baseline sales.");


        serviceFee = _netSalesQuarterly - _baselineSales; // Placeholder calculation
        safeTransfer(partyB, serviceFee);

        emit check_service_fee(); // No state change
    }

    function checkSalesActivity(uint256 _salesAchieved, uint256 _minSalesRequired) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(_salesAchieved < _minSalesRequired, "Sales target achieved.");

        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit check_sales_activity();
        emit StateTransition(State.active, State.terminated);
    }


    function checkIpOwnership(bool _ipOwnershipClaimed) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(_ipOwnershipClaimed, "IP ownership not claimed.");

        violationDetails = "IP ownership violation";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit check_ip_ownership();
        emit StateTransition(State.active, State.violated);
    }

    function performAudit(bool _auditRequest) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(_auditRequest, "Audit not requested.");

        auditStatus = "completed";

        emit perform_audit(); // No state change
    }

}
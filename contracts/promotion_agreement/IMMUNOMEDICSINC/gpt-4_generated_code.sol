pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, expired, violated, terminated }
    State public currentState = State.draft;

    address public partyA;
    address public partyB;
    bool public partyA_Signed;
    bool public partyB_Signed;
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

    constructor(){
        partyA = address(0x0);
        partyB = address(0x0);
        partyA_Signed = false;
        partyB_Signed = false;
        execDate = 1554438400; 
        endDate = 1585699200; 
        terminationDate = 0;
        violationDate = 0;
        competingProd = false;
        competingApproval = false;
        isAcquired = true;
        salesReq = false;
        minSales = 10000000;
        serviceFee = 0;
        auditNoticeDate = 0;
        auditStatus = "inactive";
    }
        
    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if(msg.sender == partyA) {
            partyA_Signed = true; }
        else if (msg.sender == partyB) {
            partyB_Signed = true; }
        if( partyA_Signed && partyB_Signed && block.timestamp >= execDate && block.timestamp <= endDate ) {
            currentState = State.active;
        }
    }

    function checkEffectivePeriod() public {
        require(currentState == State.active, "Invalid state transition.");
        if (block.timestamp > endDate ) {
            currentState = State.expired;
        }
    }

    function checkCompetingProducts(bool _competingApproval, bool _competingProd) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(_competingApproval == false && _competingProd == true, "No competing product violation detected.");
        violationDetails = "Marketing of competing product";
        violationDate = block.timestamp;
        currentState = State.violated;
    }

    function checkEmploymentRestriction(bool _employeeViolation) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(_employeeViolation == true, "Employment solicitation violation not detected.");
        violationDetails = "Employment solicitation violation";
        violationDate = block.timestamp;
        currentState = State.violated;
    }
        
    function checkSafetyRecords(bool _safetyRecordsDestroyed) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(_safetyRecordsDestroyed == true, "Safety records destroyed violation not detected.");
        violationDetails = "Failure to notify before record destruction";
        violationDate = block.timestamp;
        currentState = State.violated;
    }

    function checkAcquisition(bool _isAcquired, bool _salesReq) public {
        require(currentState == State.active, "Invalid state transition.");
        require(_isAcquired == true && _salesReq == true, "Acquisition or Sales requirement violation not detected.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
    }

    function checkServiceFee(uint _netSalesQuarterly, uint _baselineSales) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(_netSalesQuarterly > _baselineSales, "No service fee violation detected."); 
        serviceFee = _netSalesQuarterly - _baselineSales;
        payable(partyB).transfer(serviceFee);
    }

    function checkSalesActivity(uint _salesAchieved, uint _minSalesRequired) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(_salesAchieved < _minSalesRequired, "No sales activity violation detected.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
    }

    function checkIpOwnership(bool _ipOwnershipClaimed) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(_ipOwnershipClaimed == true, "IP ownership violation not detected.");
        violationDetails = "IP ownership violation";
        violationDate = block.timestamp;
        currentState = State.violated;
    }

    function performAudit(bool _auditRequest) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(_auditRequest == true, "Audit request is not true.");
        auditStatus = "completed";
    }

}
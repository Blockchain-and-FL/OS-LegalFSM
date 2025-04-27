// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Expired, Violated, Terminated }
    State public currentState;

    struct Party {
        address wallet;
        bool signed;
    }

    // Parties involved in the agreement
    Party public partyA;
    Party public partyB;

    // Agreement details and conditions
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
    string public auditStatus = "inactive";

    // Events
    event SignAgreement();
    event StateTransition(State from, State to);
    event ViolationDetailsUpdated(string details);
    event TerminationRecorded(uint256 date);
    event ViolationRecorded(uint256 date);
    event ServiceFeeCalculatedAndTransferred(uint256 fee);
    event AuditPerformed();

    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor(address _partyA, address _partyB) {
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
        currentState = State.Draft;
        execDate = 1554422400; // 2019-04-05
        endDate = 1585612800; // 2020-03-31
        minSales = 10000000;
        serviceFee = 0;
    }

    function signAgreement() public {
        require(currentState == State.Draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed && block.timestamp >= execDate && block.timestamp <= endDate) {
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        
        emit SignAgreement();
    }

    function checkEffectivePeriod() public {
        require(currentState == State.Active, "Invalid state.");
        require(block.timestamp > endDate, "Contract is still within the effective period.");
        
        currentState = State.Expired;
        emit StateTransition(State.Active, State.Expired);
    }

    function checkCompetingProducts(bool _competingApproval, bool _competingProd) public onlyPartyA {
        require(currentState == State.Active, "Invalid state.");
        require(!_competingApproval && _competingProd, "No competing product or approval issue.");

        violationDetails = "Marketing of competing product";
        violationDate = block.timestamp;
        currentState = State.Violated;

        emit ViolationDetailsUpdated(violationDetails);
        emit ViolationRecorded(violationDate);
        emit StateTransition(State.Active, State.Violated);
    }

    function checkEmploymentRestriction(bool _employeeViolation) public onlyPartyB {
        require(currentState == State.Active, "Invalid state.");
        require(_employeeViolation, "No employment restriction violation.");

        violationDetails = "Employment solicitation violation";
        violationDate = block.timestamp;
        currentState = State.Violated;

        emit ViolationDetailsUpdated(violationDetails);
        emit ViolationRecorded(violationDate);
        emit StateTransition(State.Active, State.Violated);
    }

    function checkSafetyRecords(bool _safetyRecordsDestroyed) public onlyPartyB {
        require(currentState == State.Active, "Invalid state.");
        require(_safetyRecordsDestroyed, "Safety records not destroyed.");

        violationDetails = "Failure to notify before record destruction";
        violationDate = block.timestamp;

        emit ViolationDetailsUpdated(violationDetails);
        emit ViolationRecorded(violationDate);
    }

    function checkAcquisition(bool _isAcquired, bool _salesReq) public {
        require(currentState == State.Active, "Invalid state.");
        require(_isAcquired && _salesReq, "Acquisition conditions not met.");
        
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        
        emit TerminationRecorded(terminationDate);
        emit StateTransition(State.Active, State.Terminated);
    }

    function checkServiceFee(uint256 _netSalesQuarterly, uint256 _baselineSales) public onlyPartyA {
        require(currentState == State.Active, "Invalid state.");
        require(_netSalesQuarterly > _baselineSales, "Sales conditions not met.");

        serviceFee = _netSalesQuarterly - _baselineSales;
        payable(partyB.wallet).transfer(serviceFee);

        emit ServiceFeeCalculatedAndTransferred(serviceFee);
    }

    function checkSalesActivity(uint256 _salesAchieved, uint256 _minSalesRequired) public onlyPartyA {
        require(currentState == State.Active, "Invalid state.");
        require(_salesAchieved < _minSalesRequired, "Sales activity not below requirement.");

        terminationDate = block.timestamp;
        currentState = State.Terminated;
        
        emit TerminationRecorded(terminationDate);
        emit StateTransition(State.Active, State.Terminated);
    }

    function checkIPOwnership(bool _ipOwnershipClaimed) public onlyPartyB {
        require(currentState == State.Active, "Invalid state.");
        require(_ipOwnershipClaimed, "IP ownership not claimed.");

        violationDetails = "IP ownership violation";
        violationDate = block.timestamp;
        currentState = State.Violated;

        emit ViolationDetailsUpdated(violationDetails);
        emit ViolationRecorded(violationDate);
        emit StateTransition(State.Active, State.Violated);
    }

    function performAudit(bool _auditRequest) public onlyPartyA {
        require(currentState == State.Active, "Invalid state.");
        require(_auditRequest, "Audit request not received.");

        auditStatus = "completed";
        emit AuditPerformed();
    }
}

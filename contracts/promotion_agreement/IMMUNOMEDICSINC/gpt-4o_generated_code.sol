// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMAgreement {
    enum State { Draft, Active, Violated, Expired, Terminated }
    
    struct Party {
        address wallet;
        bool signed;
    }
    
    Party public partyA;
    Party public partyB;
    
    State public currentState;
    uint256 public execDate;
    uint256 public endDate;
    uint256 public terminationDate;
    uint256 public violationDate;
    string public violationDetails;
    uint256 public minSales;
    uint256 public serviceFee;
    uint256 public auditNoticeDate;
    string public auditStatus;
    
    bool public competingProd;
    bool public competingApproval;
    bool public isAcquired;
    bool public salesReq;
    
    event StateTransition(State from, State to);
    event SignAgreement(address party);
    event CheckEffectivePeriod();
    event CheckCompetingProducts(bool competingApproval, bool competingProd);
    event CheckEmploymentRestriction(bool employeeViolation);
    event CheckSafetyRecords(bool safetyRecordsDestroyed);
    event CheckAcquisition(bool isAcquired, bool salesReq);
    event CheckServiceFee(uint256 netSalesQuarterly, uint256 baselineSales);
    event CheckSalesActivity(uint256 salesAchieved, uint256 minSalesRequired);
    event CheckIPOwnership(bool ipOwnershipClaimed);
    event PerformAudit(bool auditRequest);
    
    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }
    
    constructor(address _partyA, address _partyB) {
        partyA = Party(_partyA, false);
        partyB = Party(_partyB, false);
        currentState = State.Draft;
        execDate = 1554422400; // Date: 2019-04-05
        endDate = 1585612800;  // Date: 2020-03-31
        minSales = 10000000;
        auditStatus = "inactive";
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed && block.timestamp >= execDate && block.timestamp <= endDate) {
            emit SignAgreement(msg.sender);
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function checkEffectivePeriod() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > endDate, "Check period not met.");
        emit CheckEffectivePeriod();
        currentState = State.Expired;
        emit StateTransition(State.Active, State.Expired);
    }

    function checkCompetingProducts(bool _competingApproval, bool _competingProd) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(!_competingApproval && _competingProd, "Guard condition not met.");
        violationDetails = "Marketing of competing product";
        violationDate = block.timestamp;
        emit CheckCompetingProducts(_competingApproval, _competingProd);
        currentState = State.Violated;
        emit StateTransition(State.Active, State.Violated);
    }

    function checkEmploymentRestriction(bool _employeeViolation) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(_employeeViolation, "Guard condition not met.");
        violationDetails = "Employment solicitation violation";
        violationDate = block.timestamp;
        emit CheckEmploymentRestriction(_employeeViolation);
        currentState = State.Violated;
        emit StateTransition(State.Active, State.Violated);
    }

    function checkSafetyRecords(bool _safetyRecordsDestroyed) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(_safetyRecordsDestroyed, "Guard condition not met.");
        violationDetails = "Failure to notify before record destruction";
        violationDate = block.timestamp;
        emit CheckSafetyRecords(_safetyRecordsDestroyed);
    }

    function checkAcquisition(bool _isAcquired, bool _salesReq) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(_isAcquired && _salesReq, "Guard condition not met.");
        terminationDate = block.timestamp;
        emit CheckAcquisition(_isAcquired, _salesReq);
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
    }

    function checkServiceFee(uint256 _netSalesQuarterly, uint256 _baselineSales) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(_netSalesQuarterly > _baselineSales, "Guard condition not met.");
        serviceFee = _netSalesQuarterly - _baselineSales;
        emit CheckServiceFee(_netSalesQuarterly, _baselineSales);
        payable(partyB.wallet).transfer(serviceFee);
    }

    function checkSalesActivity(uint256 _salesAchieved, uint256 _minSalesRequired) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(_salesAchieved < _minSalesRequired, "Guard condition not met.");
        terminationDate = block.timestamp;
        emit CheckSalesActivity(_salesAchieved, _minSalesRequired);
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
    }

    function checkIPOwnership(bool _ipOwnershipClaimed) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(_ipOwnershipClaimed, "Guard condition not met.");
        violationDetails = "IP ownership violation";
        violationDate = block.timestamp;
        emit CheckIPOwnership(_ipOwnershipClaimed);
        currentState = State.Violated;
        emit StateTransition(State.Active, State.Violated);
    }

    function performAudit(bool _auditRequest) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(_auditRequest, "Guard condition not met.");
        auditStatus = "completed";
        emit PerformAudit(_auditRequest);
    }
}
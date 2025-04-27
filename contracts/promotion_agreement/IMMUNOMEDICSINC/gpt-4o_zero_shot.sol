// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    // Party definitions
    address public partyA = 0x123...; // Replace with actual address of Janssen Biotech, Inc.
    address public partyB = 0x456...; // Replace with actual address of Immunomedics, Inc.

    // Contract information
    bool public partyA_signed = false;
    bool public partyB_signed = false;
    bool public competingProd = false;
    bool public competingApproval = false;
    bool public isAcquired = false;
    bool public salesReq = false;
    uint public minSales = 10000000;
    uint public serviceFee = 0;
    string public auditStatus = "inactive";

    // Dates
    uint public execDate = 1554422400; // "2019-04-05" in UNIX timestamp
    uint public endDate = 1585612800; // "2020-03-31" in UNIX timestamp
    uint public terminationDate;
    uint public violationDate;
    uint public auditNoticeDate;

    // Violation details
    string public violationDetails;

    // FSM States
    enum State { Draft, Active, Expired, Terminated, Violated }
    State public currentState;

    // Events
    event AgreementSigned(address party);
    event StateTransition(State newState);
    event ViolationRecorded(string details);
    event TerminationRecorded(uint date);
    event FeeTransferred(uint amount, address to);

    constructor() {
        currentState = State.Draft;      
    }

    // Modifier to check the current state
    modifier inState(State state) {
        require(currentState == state, "Invalid state.");
        _;
    }

    // Modifier to check if the caller is either partyA or partyB
    modifier onlyParties() {
        require(msg.sender == partyA || msg.sender == partyB, "Invalid actor.");
        _;
    }

    function signAgreement() public onlyParties inState(State.Draft) {
        if (msg.sender == partyA) {
            partyA_signed = true;
        }
        if (msg.sender == partyB) {
            partyB_signed = true;
        }
        emit AgreementSigned(msg.sender);

        if (partyA_signed && partyB_signed) {
            if (block.timestamp >= execDate && block.timestamp <= endDate) {
                currentState = State.Active;
                emit StateTransition(currentState);
            }
        }
    }

    function checkEffectivePeriod() public inState(State.Active) {
        if (block.timestamp > endDate) {
            currentState = State.Expired;
            emit StateTransition(currentState);
        }
    }

    function checkCompetingProducts(bool _competingApproval, bool _competingProd) public inState(State.Active) {
        require(msg.sender == partyA, "Unauthorized actor.");
        if (!_competingApproval && _competingProd) {
            violationDetails = "Marketing of competing product";
            violationDate = block.timestamp;
            currentState = State.Violated;
            emit ViolationRecorded(violationDetails);
        }
    }

    function checkEmploymentRestriction(bool _employeeViolation) public inState(State.Active) {
        require(msg.sender == partyB, "Unauthorized actor.");
        if (_employeeViolation) {
            violationDetails = "Employment solicitation violation";
            violationDate = block.timestamp;
            currentState = State.Violated;
            emit ViolationRecorded(violationDetails);
        }
    }

    function checkSafetyRecords(bool _safetyRecordsDestroyed) public inState(State.Active) {
        require(msg.sender == partyB, "Unauthorized actor.");
        if (_safetyRecordsDestroyed) {
            violationDetails = "Failure to notify before record destruction";
            violationDate = block.timestamp;
            emit ViolationRecorded(violationDetails);
        }
    }

    function checkAcquisition(bool _isAcquired, bool _salesReq) public onlyParties inState(State.Active) {
        if (_isAcquired && _salesReq) {
            terminationDate = block.timestamp;
            currentState = State.Terminated;
            emit TerminationRecorded(terminationDate);
            emit StateTransition(currentState);
        }
    }

    function checkServiceFee(uint _netSalesQuarterly, uint _baselineSales) public inState(State.Active) {
        require(msg.sender == partyA, "Unauthorized actor.");
        if (_netSalesQuarterly > _baselineSales) {
            serviceFee = _netSalesQuarterly - _baselineSales;
            payable(partyB).transfer(serviceFee);
            emit FeeTransferred(serviceFee, partyB);
        }
    }

    function checkSalesActivity(uint _salesAchieved, uint _minSalesRequired) public inState(State.Active) {
        require(msg.sender == partyA, "Unauthorized actor.");
        if (_salesAchieved < _minSalesRequired) {
            terminationDate = block.timestamp;
            currentState = State.Terminated;
            emit TerminationRecorded(terminationDate);
            emit StateTransition(currentState);
        }
    }

    function checkIpOwnership(bool _ipOwnershipClaimed) public inState(State.Active) {
        require(msg.sender == partyB, "Unauthorized actor.");
        if (_ipOwnershipClaimed) {
            violationDetails = "IP ownership violation";
            violationDate = block.timestamp;
            currentState = State.Violated;
            emit ViolationRecorded(violationDetails);
        }
    }

    function performAudit(bool _auditRequest) public inState(State.Active) {
        require(msg.sender == partyA, "Unauthorized actor.");
        if (_auditRequest) {
            auditStatus = "completed";
            emit ViolationRecorded("Audit completed");
        }
    }
    
    receive() external payable {
        // Function to receive ether. msg.data must be empty
    }

    fallback() external payable {
        // Function is called when msg.data is not empty
    }
}

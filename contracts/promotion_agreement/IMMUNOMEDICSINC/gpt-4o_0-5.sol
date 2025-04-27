// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { draft, active, expired, violated, terminated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint public execDate = 1554422400; // 2019-04-05
    uint public endDate = 1585612800; // 2020-03-31
    uint public terminationDate;
    uint public violationDate;
    uint public auditNoticeDate;
    uint public minSales = 10000000;
    uint public serviceFee;
    string public auditStatus = "inactive";
    string public violationDetails;

    bool public competingProd = false;
    bool public competingApproval = false;
    bool public isAcquired = false;
    bool public salesReq = false;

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

    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party("Janssen Biotech, Inc.", _partyAWallet, false);
        partyB = Party("Immunomedics, Inc.", _partyBWallet, false);
        currentState = State.draft;
    }

    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Unauthorized: Not Party A");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized: Not Party B");
        _;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        } else {
            revert("Unauthorized party.");
        }

        if (partyA.signed && partyB.signed && block.timestamp >= execDate && block.timestamp <= endDate) {
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }

        emit sign_agreement();
    }

    function checkEffectivePeriod() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate, "Contract period not ended.");
        currentState = State.expired;
        emit StateTransition(State.active, State.expired);
        emit check_effective_period();
    }

    function checkCompetingProducts(bool _competingApproval, bool _competingProd) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(!_competingApproval && _competingProd, "Guard conditions not met.");
        violationDetails = "Marketing of competing product";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit check_competing_products();
    }

    function checkEmploymentRestriction(bool _employeeViolation) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(_employeeViolation, "Guard conditions not met.");
        violationDetails = "Employment solicitation violation";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit check_employment_restriction();
    }

    function checkSafetyRecords(bool _safetyRecordsDestroyed) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(_safetyRecordsDestroyed, "Guard conditions not met.");
        violationDetails = "Failure to notify before record destruction";
        violationDate = block.timestamp;
        emit check_safety_records();
    }

    function checkAcquisition(bool _isAcquired, bool _salesReq) public {
        require(currentState == State.active, "Invalid state transition.");
        require(_isAcquired && _salesReq, "Guard conditions not met.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit check_acquisition();
    }

    function checkServiceFee(uint _netSalesQuarterly, uint _baselineSales) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(_netSalesQuarterly > _baselineSales, "Guard conditions not met.");
        serviceFee = _netSalesQuarterly - _baselineSales;
        safeTransfer(payable(partyB.wallet), serviceFee);
        emit check_service_fee();
    }

    function checkSalesActivity(uint _salesAchieved, uint _minSalesRequired) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(_salesAchieved < _minSalesRequired, "Guard conditions not met.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit check_sales_activity();
    }

    function checkIpOwnership(bool _ipOwnershipClaimed) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(_ipOwnershipClaimed, "Guard conditions not met.");
        violationDetails = "IP ownership violation";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit check_ip_ownership();
    }

    function performAudit(bool _auditRequest) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(_auditRequest, "Guard conditions not met.");
        auditStatus = "completed";
        emit perform_audit();
    }

    function safeTransfer(address payable recipient, uint amount) private {
        require(address(this).balance >= amount, "Insufficient balance for transfer");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }

    receive() external payable {}
}
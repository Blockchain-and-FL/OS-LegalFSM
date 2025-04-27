// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated }
    State public currentState;
    
    struct Party {
        string name;
        bool signed;
        bool controlChangeOccurred;
    }
    
    Party public partyA;
    Party public partyB;
    
    uint256 public agreementStartDate = 1573516800; // "2019-11-12" to timestamp
    string public territory = "US";
    uint256 public expectedCustomerLocations = 25;
    uint256 public expectedBarrelsPerYear = 7500;
    uint256 public renewalPeriod = 5 * 365 days;
    uint256 public terminationNoticePeriod = 120 days;
    uint256 public paymentCalculationPeriod = 18 * 30 days;
    uint256 public revenueShareInitial = 75; // 7.5%
    uint256 public revenueShareSubsequent = 150; // 15%
    bool public assignmentAllowed = false;
    
    bool public isTerminated = false;
    bool public isRenewed = false;
    
    mapping(uint256 => uint256) public clientBarrel;
    mapping(uint256 => uint256) public netProfits;
    
    uint256 public executionDate;
    uint256 public nextPerformanceCheckDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public changeControlDate;
    uint256 public assignDate;
    
    event StateTransition(State from, State to);
    event ContractSigned(string actor);
    event ContractRenewed();
    event AnnualPerformanceReviewed();
    event TerminationNoticeIssued();
    event Termination(Date timestamp);
    event ProductInstallationProfit(uint256 amount);
    event ChangeOfControl();
    event OneTimePayment(uint256 amount);
    event AssignmentSubcontractor(string subcontractor);

    modifier onlyPartyAOrB() {
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyA.name)) ||
                keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyB.name)), "Not authorized");
        _;
    }

    modifier onlyInState(State _state) {
        require(currentState == _state, "Invalid state");
        _;
    }
    
    constructor() {
        partyA = Party("Hydraspin", false, false);
        partyB = Party("BESTEV MANAGEMENT, LLC", false, false);
        currentState = State.Draft;
    }
    
    function signContract() external onlyPartyAOrB onlyInState(State.Draft) {
        if (keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyA.name))) {
            partyA.signed = true;
            emit ContractSigned(partyA.name);
        } else if (keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyB.name))) {
            partyB.signed = true;
            emit ContractSigned(partyB.name);
        }
        
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            nextPerformanceCheckDate = executionDate + 12 * 30 days;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
    }
    
    function contractRenewalCheck() external onlyInState(State.Active) {
        require(block.timestamp > executionDate + renewalPeriod && !isTerminated, "Cannot renew contract");
        isRenewed = true;
        emit ContractRenewed();
    }
    
    function annualPerformanceReview(uint256 customerLocations, uint256[] calldata clientBarrels) external onlyInState(State.Active) {
        if (isRenewed) expectedCustomerLocations = 50;
        
        require(block.timestamp > nextPerformanceCheckDate, "Review period not reached");
        require(customerLocations >= expectedCustomerLocations, "Customer location requirement not met");
        
        for (uint256 i = 0; i < clientBarrels.length; i++) {
            require(clientBarrels[i] > expectedBarrelsPerYear, "Barrels per year requirement not met");
        }
        
        nextPerformanceCheckDate += 12 * 30 days;
        emit AnnualPerformanceReviewed();
    }
    
    function annualPerformanceReviewFailed(uint256 customerLocations, uint256[] calldata clientBarrels) external onlyInState(State.Active) {
        if (isRenewed) expectedCustomerLocations = 50;
        
        require(block.timestamp > nextPerformanceCheckDate, "Review period not reached");
        
        bool locationFailure = customerLocations < expectedCustomerLocations;
        bool barrelFailure = false;
        
        for (uint256 i = 0; i < clientBarrels.length; i++) {
            if (clientBarrels[i] <= expectedBarrelsPerYear) {
                barrelFailure = true;
                break;
            }
        }
        
        require(locationFailure || barrelFailure, "No failure conditions met");
        terminationNoticeDate = block.timestamp;
        currentState = State.Terminated;
        emit TerminationNoticeIssued();
    }
    
    function productInstallationProfit(uint256[] calldata profits) external onlyInState(State.Active) {
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyA.name)), "Not authorized");
        
        uint256 totalProfits;
        uint256 revenueShare;
        
        for (uint256 i = 0; i < profits.length; i++) {
            totalProfits += profits[i];
            if (i < 10) {
                revenueShare += (profits[i] * revenueShareInitial) / 1000;
            } else {
                revenueShare += (profits[i] * revenueShareSubsequent) / 1000;
            }
        }
        
        payable(partyB.name).transfer(revenueShare);
        emit ProductInstallationProfit(revenueShare);
    }
    
    function changeOfControlOccur() external onlyInState(State.Active) {
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyA.name)), "Not authorized");
        
        partyA.controlChangeOccurred = true;
        changeControlDate = block.timestamp;
        isTerminated = true;
        emit ChangeOfControl();
    }
    
    function oncePaymentOnChange(uint256 last18MonthsNetProfit, uint256 last30DaysNetProfit) external onlyInState(State.Active) {
        require(partyA.controlChangeOccurred, "Change of control not occurred");
        
        uint256 oneTimePayment = last18MonthsNetProfit > last30DaysNetProfit * 18 ? last18MonthsNetProfit : last30DaysNetProfit * 18;
        payable(partyB.name).transfer(oneTimePayment);
        currentState = State.Terminated;
        emit OneTimePayment(oneTimePayment);
    }
    
    function acquireApprovalAssign(bool _assignmentAllowed) external onlyInState(State.Active) {
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyA.name)), "Not authorized");
        assignmentAllowed = _assignmentAllowed;
    }
    
    function assignSubcontractors(string calldata subcontractor) external onlyInState(State.Active) {
        require(assignmentAllowed, "Assignment not allowed");
        
        assignDate = block.timestamp;
        partyA.name = subcontractor;
        emit AssignmentSubcontractor(subcontractor);
    }
    
    function terminateNotification() external onlyPartyAOrB onlyInState(State.Active) {
        terminationNoticeDate = block.timestamp;
        emit TerminationNoticeIssued();
    }
    
    function terminateAgreement() external onlyInState(State.Active) {
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination period not reached");
        
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit Termination(terminationDate);
    }
}
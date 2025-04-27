// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { Draft, Active, Terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
        bool controlChangeOccurred;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public nextPerformanceCheckDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public changeControlDate;
    uint256 public agreementStartDate = 1573516800; // 2019-11-12
    uint256 public renewalPeriod = 5 * 365 days;
    uint256 public terminationNoticePeriod = 120 days;
    uint256 public paymentCalculationPeriod = 18 * 30 days;
    uint256 public expectedCustomerLocations = 25;
    uint256 public expectedBarrelsPerYear = 7500;
    uint256[] public clientBarrel;
    uint256[] public netProfits;
    bool public isTerminated = false;
    bool public isRenewed = false;
    bool public assignmentAllowed = false;
    uint256 public revenueShareInitial = 75; // Represented as 7.5%
    uint256 public revenueShareSubsequent = 150; // Represented as 15%

    event StateTransition(State from, State to);
    event SignContractByParty();
    event ContractRenewalCheck();
    event AnnualPerformanceReview();
    event AnnualPerformanceReviewFailed();
    event ProductInstallationProfit();
    event ChangeOfControlOccur();
    event OncePaymentOnChange();
    event AcquireApprovalAssign();
    event AssignSubcontractors();
    event TerminateNotification();
    event TerminateAgreement();

    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Unauthorized: Not Party A");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized: Not Party B");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized: Not an authorized party");
        _;
    }

    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA = Party("Hydraspin", _partyAWallet, false, false);
        partyB = Party("BESTEV MANAGEMENT, LLC", _partyBWallet, false, false);
        currentState = State.Draft;
    }

    function signContractByParty() public onlyEitherParty {
        require(currentState == State.Draft, "Invalid state transition.");
        
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            nextPerformanceCheckDate = executionDate + 12 * 30 days;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

        emit SignContractByParty();
    }

    function contractRenewalCheck() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > executionDate + renewalPeriod, "Renewal period not reached.");
        require(!isTerminated, "Contract is terminated.");

        isRenewed = true;
        emit ContractRenewalCheck();
    }

    function annualPerformanceReview(uint256 customerLocations, uint256[] memory clientBarrels) public {
        require(currentState == State.Active, "Invalid state transition.");
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }
        require(block.timestamp > nextPerformanceCheckDate, "Performance check date not reached.");
        require(customerLocations >= expectedCustomerLocations, "Customer locations not met.");
        
        for (uint256 i = 0; i < clientBarrels.length; i++) {
            require(clientBarrels[i] > expectedBarrelsPerYear, "Barrel count not met.");
        }

        nextPerformanceCheckDate += 12 * 30 days;
        emit AnnualPerformanceReview();
    }

    function annualPerformanceReviewFailed(uint256 customerLocations, uint256[] memory clientBarrels) public {
        require(currentState == State.Active, "Invalid state transition.");
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }
        require(block.timestamp > nextPerformanceCheckDate, "Performance check date not reached.");
        
        bool criteriaFailed = customerLocations < expectedCustomerLocations;
        for (uint256 i = 0; i < clientBarrels.length; i++) {
            if (clientBarrels[i] <= expectedBarrelsPerYear) {
                criteriaFailed = true;
                break;
            }
        }
        require(criteriaFailed, "Performance criteria not failed.");

        terminationNoticeDate = block.timestamp;
        currentState = State.Terminated;
        emit AnnualPerformanceReviewFailed();
        emit StateTransition(State.Active, State.Terminated);
    }

    function productInstallationProfit(uint256[] memory netProfits) public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");

        uint256 totalInstallations = netProfits.length;
        uint256 revenueShare = totalInstallations <= 10 ? revenueShareInitial : revenueShareSubsequent;
        
        for (uint256 i = 0; i < totalInstallations; i++) {
            uint256 share = (netProfits[i] * revenueShare) / 1000; // Convert percentage to fraction
            partyB.wallet.transfer(share);
        }
        
        emit ProductInstallationProfit();
    }

    function changeOfControlOccur() public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");

        partyA.controlChangeOccurred = true;
        changeControlDate = block.timestamp;
        isTerminated = true;
        emit ChangeOfControlOccur();
    }

    function oncePaymentOnChange(uint256 last18monthsNetProfit, uint256 last30daysNetProfit) public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        require(partyA.controlChangeOccurred, "Control change not occurred.");

        uint256 oneTimePayment = last18monthsNetProfit > (last30daysNetProfit * 18) ? last18monthsNetProfit : (last30daysNetProfit * 18);
        partyB.wallet.transfer(oneTimePayment);
        currentState = State.Terminated;
        emit OncePaymentOnChange();
        emit StateTransition(State.Active, State.Terminated);
    }

    function acquireApprovalAssign(bool _assignmentAllowed) public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        assignmentAllowed = _assignmentAllowed;
        emit AcquireApprovalAssign();
    }

    function assignSubcontractors(address payable subcontractor) public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(assignmentAllowed, "Assignment not allowed.");

        partyA.wallet = subcontractor;
        emit AssignSubcontractors();
    }

    function terminateNotification() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        terminationNoticeDate = block.timestamp;
        emit TerminateNotification();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination notice period not passed.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }
}

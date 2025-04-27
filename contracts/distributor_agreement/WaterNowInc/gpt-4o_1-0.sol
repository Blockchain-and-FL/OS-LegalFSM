// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
        bool controlChangeOccurred;
    }

    Party public partyA = Party("Hydraspin", payable(address(0)), false, false);
    Party public partyB = Party("BESTEV MANAGEMENT, LLC", payable(address(0)), false, false);

    uint256 public executionDate;
    uint256 public nextPerformanceCheckDate;
    uint256 public arrivalDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public renewalPeriod = 5 * 365 days;
    uint256 public terminationNoticePeriod = 120 days;
    uint256 public nextRenewalPeriod = 12 * 30 days;
    uint256 public paymentCalculationPeriod = 18 * 30 days;
    uint256 public expectedCustomerLocations = 25;
    uint256 public expectedBarrelsPerYear = 7500;
    uint256 public revenueShareInitial = 75; // 7.5% representation for simplicity
    uint256 public revenueShareSubsequent = 150; // 15% representation for simplicity
    bool public isTerminated = false;
    bool public isRenewed = false;
    bool public assignmentAllowed = false;
    mapping(address => uint256) public clientBarrel;
    mapping(address => uint256) public netProfits;

    event sign_contract_by_party();
    event contract_renewal_check();
    event annual_performance_review();
    event annual_performance_review_failed();
    event product_installation_profit();
    event change_of_control_occur();
    event once_payment_on_change();
    event acquire_approval_assign();
    event assign_subcontractors();
    event terminate_notification();
    event terminate_agreement();
    event StateTransition(State from, State to);

    modifier onlyParty(Party memory party) {
        require(msg.sender == party.wallet, "Unauthorized party.");
        _;
    }

    constructor() {
        currentState = State.Draft;
        // Initialization with hypothetical addresses
        partyA.wallet = payable(0xdD2FD4581271e230360230F9337D5c0430Bf44C0); // Party A Address
        partyB.wallet = payable(0x5B38Da6a701c568545dCfcB03FcB875F56beddC4); // Party B Address
    }

    function signContractByParty() public {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        }
        if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            nextPerformanceCheckDate = executionDate + 12 * 30 days;
            currentState = State.Active;
            emit sign_contract_by_party();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck() public {
        require(currentState == State.Active, "Invalid state.");
        require(block.timestamp >= executionDate + renewalPeriod, "Renewal period not reached.");
        require(!isTerminated, "Contract is already terminated.");
        isRenewed = true;
        emit contract_renewal_check();
    }

    function annualPerformanceReview(uint256 customerLocations, uint256[] memory clientBarrels) public {
        require(currentState == State.Active, "Invalid state.");
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }
        require(block.timestamp > nextPerformanceCheckDate, "Performance review not due.");
        require(customerLocations >= expectedCustomerLocations, "Customer locations not sufficient.");

        bool allGreater = true;
        for (uint256 i = 0; i < clientBarrels.length; i++) {
            if (clientBarrels[i] <= expectedBarrelsPerYear) {
                allGreater = false;
                break;
            }
        }
        require(allGreater, "Client barrels not sufficient.");
        nextPerformanceCheckDate += 12 * 30 days;
        emit annual_performance_review();
    }

    function annualPerformanceReviewFailed(uint256 customerLocations, uint256[] memory clientBarrels) public {
        require(currentState == State.Active, "Invalid state.");
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }
        require(block.timestamp > nextPerformanceCheckDate, "Performance review not due.");
        
        bool allGreater = true;
        for (uint256 i = 0; i < clientBarrels.length; i++) {
            if (clientBarrels[i] <= expectedBarrelsPerYear) {
                allGreater = false;
                break;
            }
        }

        require(customerLocations < expectedCustomerLocations || !allGreater, "Conditions not met for failure.");
        terminationNoticeDate = block.timestamp;
        currentState = State.Terminated;
        emit annual_performance_review_failed();
        emit StateTransition(State.Active, State.Terminated);
    }

    function productInstallationProfit(uint256 totalInstalls, uint256 totalRevenue) public onlyParty(partyA) {
        require(currentState == State.Active, "Invalid state.");
        
        uint256 revenueShare = 0;
        if (totalInstalls <= 10) {
            revenueShare = (totalRevenue * revenueShareInitial) / 1000;
        } else {
            revenueShare = (totalRevenue * revenueShareSubsequent) / 1000;
        }
        
        safeTransfer(partyB.wallet, revenueShare);
        emit product_installation_profit();
    }

    function changeOfControlOccur() public onlyParty(partyA) {
        require(currentState == State.Active, "Invalid state.");
        partyA.controlChangeOccurred = true;
        uint256 changeControlDate = block.timestamp;
        isTerminated = true;
        emit change_of_control_occur();
    }

    function oncePaymentOnChange(uint256 last18monthsNetProfit, uint256 last30daysNetProfit) public onlyParty(partyA) {
        require(currentState == State.Active, "Invalid state.");
        require(partyA.controlChangeOccurred, "Control change hasn't occurred.");

        uint256 calculatedPayment = last18monthsNetProfit > last30daysNetProfit * 18 ? last18monthsNetProfit : last30daysNetProfit * 18;
        safeTransfer(partyB.wallet, calculatedPayment);
        currentState = State.Terminated;
        emit once_payment_on_change();
        emit StateTransition(State.Active, State.Terminated);
    }

    function acquireApprovalAssign(bool _assignmentAllowed) public onlyParty(partyA) {
        assignmentAllowed = _assignmentAllowed;
        emit acquire_approval_assign();
    }

    function assignSubcontractors(address newSubcontractor) public onlyParty(partyB) {
        require(assignmentAllowed, "Assignment not allowed.");
        partyA.wallet = payable(newSubcontractor);
        emit assign_subcontractors();
    }

    function terminateNotification() public {
        require(currentState == State.Active, "Invalid state.");
        terminationNoticeDate = block.timestamp;
        emit terminate_notification();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination notice period not passed.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit terminate_agreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function safeTransfer(address payable recipient, uint256 value) internal {
        require(address(this).balance >= value, "Insufficient balance.");
        (bool success, ) = recipient.call{value: value}("");
        require(success, "Transfer failed.");
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract DistributionAgreement {
    enum State { draft, active, terminated }

    struct Party {
        string name;
        bool signed;
        bool controlChangeOccurred;
        address wallet;
    }
    Party public partyA;
    Party public partyB;


    uint256 public agreementStartDate;
    string public territory;
    uint256 public expectedCustomerLocations;
    uint256 public expectedBarrelsPerYear;
    uint256[] public clientBarrel;
    uint256[] public netProfits;
    uint256 public renewalPeriod;
    uint256 public terminationNoticePeriod;
    bool public isTerminated;
    bool public isRenewed;
    uint256 public paymentCalculationPeriod;
    uint256 public revenueShareInitial;
    uint256 public revenueShareSubsequent;
    bool public assignmentAllowed;

    uint256 public executionDate;
    uint256 public nextPerformanceCheckDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public changeControlDate;
    uint256 public assignDate;


    State public currentState;

    modifier inState(State _state) {
        require(currentState == _state, "Invalid state for this action.");
        _;
    }

    event terminate_agreement();
    event sign_contract_by_party();
    event StateTransition(State from, State to);
    event contract_renewal_check();
    event annual_performance_review();
    event annual_performance_review_failed();

    event change_of_control_occur();
    event product_installation_profit();
    event once_payment_on_change();
    event acquire_approval_assign();
    event terminate_notification();
    event assign_subcontractors();


    constructor(address payable _partyA, address payable _partyB) {
        partyA.wallet = _partyA;
        partyA.name = "Hydraspin";
        partyB.wallet = _partyB;
        partyB.name= "BESTEV MANAGEMENT, LLC";
        agreementStartDate = 1573545600;
        territory = "US";
        expectedCustomerLocations = 25;
        expectedBarrelsPerYear = 7500;
        renewalPeriod = 5 * 365 days;
        terminationNoticePeriod = 120 days;
        isTerminated = false;
        isRenewed = false;
        paymentCalculationPeriod = 18 * 30 days;
        revenueShareInitial = 75 * 100;
        revenueShareSubsequent = 150 * 100;
        assignmentAllowed = false;
        currentState = State.draft;

    }

    function safeTransfer(address payable _to, uint256 _amount) internal {
        require(address(this).balance >= _amount, "Insufficient balance.");
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }


    function signContractByParty() public inState(State.draft) {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet){
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            nextPerformanceCheckDate = executionDate + 12 * 30 days;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }

        emit sign_contract_by_party();

    }


    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= executionDate + renewalPeriod, "Renewal period not reached.");
        require(!isTerminated, "Contract is terminated.");
        isRenewed = true;
        emit contract_renewal_check();
    }


    function annualPerformanceReview(uint256 customerLocations, uint256[] memory clientBarrels) public inState(State.active) {
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }
        require(block.timestamp > nextPerformanceCheckDate,"Not time for review yet.");
        require(customerLocations >= expectedCustomerLocations, "Customer location target not met.");
       for (uint i = 0; i < clientBarrels.length; i++) {
            require(clientBarrels[i] > expectedBarrelsPerYear, "Barrel target not met for all entries.");
        }
        nextPerformanceCheckDate +=  12 * 30 days;
        emit annual_performance_review();
    }


    function annualPerformanceReviewFailed(uint256 customerLocations, uint256[] memory clientBarrels) public inState(State.active) {
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }
        require(block.timestamp > nextPerformanceCheckDate, "Not time for review yet.");
        require(customerLocations < expectedCustomerLocations || !allBarrelsGreaterThanExpected(clientBarrels), "Performance targets met.");
        terminationNoticeDate = block.timestamp;
        currentState = State.terminated;
        emit annual_performance_review_failed();
        emit StateTransition(State.active, State.terminated);

    }

    function allBarrelsGreaterThanExpected(uint256[] memory clientBarrels) internal view returns (bool) {
       for (uint i = 0; i < clientBarrels.length; i++) {
            if(clientBarrels[i] <= expectedBarrelsPerYear){
                return false;
            }
        }
        return true;
    }

    function productInstallationProfit(uint256[] memory _netProfits) public inState(State.active) {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        netProfits = _netProfits;
        uint256 revenueShare;
        uint256 totalRevenue = 0;
       for (uint i = 0; i < _netProfits.length; i++) {
            if(i < 10){
                revenueShare = (_netProfits[i] * revenueShareInitial)/10000;
            }else {
                revenueShare = (_netProfits[i] * revenueShareSubsequent)/10000;
            }
            totalRevenue += revenueShare;
        }
        safeTransfer(payable(partyB.wallet), totalRevenue);
        emit product_installation_profit();
    }



    function changeOfControlOccur() public inState(State.active) {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        partyA.controlChangeOccurred = true;
        changeControlDate = block.timestamp;
        isTerminated = true;
        emit change_of_control_occur();
    }


    function oncePaymentOnChange(uint256 last18monthsNetProfit, uint256 last30daysNetProfit) public inState(State.active) {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(partyA.controlChangeOccurred, "No change of control occurred.");
        uint256 oneTimePayment = last30daysNetProfit * 18;
        if(last18monthsNetProfit > oneTimePayment){
            oneTimePayment = last18monthsNetProfit;
        }

        safeTransfer(payable(partyB.wallet), oneTimePayment);
        currentState = State.terminated;

        emit once_payment_on_change();
        emit StateTransition(State.active, State.terminated);
    }


    function acquireApprovalAssign(bool _assignmentAllowed) public inState(State.active) {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        assignmentAllowed = _assignmentAllowed;
        emit acquire_approval_assign();
    }

    function assignSubcontractors(address payable subcontractor) public inState(State.active) {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(assignmentAllowed, "Assignment not allowed.");
        assignDate = block.timestamp;
        partyA.wallet = subcontractor;
        emit assign_subcontractors();
    }


    function terminateNotification() public inState(State.active) {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        terminationNoticeDate = block.timestamp;
        emit terminate_notification();
    }


    function terminateAgreement() public inState(State.active) {

        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination notice period not passed.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;

        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }
}


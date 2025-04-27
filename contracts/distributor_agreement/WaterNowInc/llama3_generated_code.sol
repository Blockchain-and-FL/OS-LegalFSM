pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated }
    State public currentState;

    address public partyA;
    address public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint public agreementStartDate;
    string public territory;
    uint public expectedCustomerLocations;
    uint public expectedBarrelsPerYear;
    uint[] public clientBarrel;
    uint[] public netProfits;
    uint public renewalPeriod;
    uint public terminationNoticePeriod;
    bool public isTerminated;
    bool public isRenewed;
    uint public paymentCalculationPeriod;
    uint public revenueShareInitial;
    uint public revenueShareSubsequent;
    bool public assignmentAllowed;
    uint public executionDate;
    uint public nextPerformanceCheckDate;
    bool public partyAControlChangeOccurred;
    uint public changeControlDate;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public assignDate;

    event sign_contract_by_party(address indexed actor);
    event contract_renewal_check();
    event annual_performance_review(uint customerLocations, uint[] clientBarrels);
    event annual_performance_review_failed(uint customerLocations, uint[] clientBarrels);
    event product_installation_profit(uint[] netProfits);
    event change_of_control_occur();
    event once_payment_on_change(uint last18monthsNetProfit, uint last30daysNetProfit);
    event acquire_approval_assign(bool assignmentAllowed);
    event assign_subcontractors(address subcontractor);
    event terminate_notification();
    event terminate_agreement();
    event StateTransition(State from, State to);

    constructor() {
        partyAName = "Hydraspin";
        partyBName = "BESTEV MANAGEMENT, LLC";
        partyASigned = false;
        partyBSigned = false;
        agreementStartDate = 1573545600; // 2019-11-12
        territory = "US";
        expectedCustomerLocations = 25;
        expectedBarrelsPerYear = 7500;
        renewalPeriod = 5 * 365 days;
        terminationNoticePeriod = 120 days;
        isTerminated = false;
        isRenewed = false;
        paymentCalculationPeriod = 18 * 30 days;
        revenueShareInitial = 75; // 7.5%
        revenueShareSubsequent = 150; // 15%
        assignmentAllowed = false;
        currentState = State.draft;
    }

    function signContractByParty() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            nextPerformanceCheckDate = executionDate + 12 * 30 days;
        }
        currentState = State.active;
        emit sign_contract_by_party(msg.sender);
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= executionDate + renewalPeriod, "Renewal period not reached.");
        require(!isTerminated, "Contract is terminated.");
        isRenewed = true;
        emit contract_renewal_check();
    }

    function annualPerformanceReview(uint customerLocations, uint[] memory clientBarrels) public {
        require(currentState == State.active, "Invalid state transition.");
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }
        require(block.timestamp > nextPerformanceCheckDate, "Performance check date not reached.");
        require(customerLocations >= expectedCustomerLocations, "Customer locations not met.");
        for (uint i = 0; i < clientBarrels.length; i++) {
            require(clientBarrels[i] > expectedBarrelsPerYear, "Client barrels not met.");
        }
        nextPerformanceCheckDate += 12 * 30 days;
        emit annual_performance_review(customerLocations, clientBarrels);
    }

    function annualPerformanceReviewFailed(uint customerLocations, uint[] memory clientBarrels) public {
        require(currentState == State.active, "Invalid state transition.");
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }
        require(block.timestamp > nextPerformanceCheckDate, "Performance check date not reached.");
        require(customerLocations < expectedCustomerLocations || !checkClientBarrels(clientBarrels, expectedBarrelsPerYear), "Performance review not failed.");
        terminationNoticeDate = block.timestamp;
        currentState = State.terminated;
        emit annual_performance_review_failed(customerLocations, clientBarrels);
        emit StateTransition(State.active, State.terminated);
    }

    function productInstallationProfit(uint[] memory netProfits) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        uint revenueShare;
        if (clientBarrel.length < 10) {
            revenueShare = revenueShareInitial;
        } else {
            revenueShare = revenueShareSubsequent;
        }
        uint revenue = calculateRevenue(netProfits, revenueShare);
        safeTransfer(payable(partyB), revenue);
        emit product_installation_profit(netProfits);
    }

    function changeOfControlOccur() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        partyAControlChangeOccurred = true;
        changeControlDate = block.timestamp;
        isTerminated = true;
        emit change_of_control_occur();
    }

    function oncePaymentOnChange(uint last18monthsNetProfit, uint last30daysNetProfit) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(partyAControlChangeOccurred, "Control change not occurred.");
        uint oneTimePayment = calculateOneTimePayment(last18monthsNetProfit, last30daysNetProfit);
        safeTransfer(payable(partyB), oneTimePayment);
        currentState = State.terminated;
        emit once_payment_on_change(last18monthsNetProfit, last30daysNetProfit);
        emit StateTransition(State.active, State.terminated);
    }

    function acquireApprovalAssign(bool assignmentAllowed) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        this.assignmentAllowed = assignmentAllowed;
        emit acquire_approval_assign(assignmentAllowed);
    }

    function assignSubcontractors(address subcontractor) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(assignmentAllowed, "Assignment not allowed.");
        assignDate = block.timestamp;
        partyAName = subcontractor;
        emit assign_subcontractors(subcontractor);
    }

    function terminateNotification() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        terminationNoticeDate = block.timestamp;
        emit terminate_notification();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination notice period not reached.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function checkClientBarrels(uint[] memory clientBarrels, uint expectedBarrelsPerYear) internal pure returns (bool) {
        for (uint i = 0; i < clientBarrels.length; i++) {
            if (clientBarrels[i] <= expectedBarrelsPerYear) {
                return false;
            }
        }
        return true;
    }

    function calculateRevenue(uint[] memory netProfits, uint revenueShare) internal pure returns (uint) {
        uint revenue = 0;
        for (uint i = 0; i < netProfits.length; i++) {
            revenue += netProfits[i] * revenueShare / 100;
        }
        return revenue;
    }

    function calculateOneTimePayment(uint last18monthsNetProfit, uint last30daysNetProfit) internal pure returns (uint) {
        return max(last18monthsNetProfit, last30daysNetProfit * 18);
    }

    function max(uint a, uint b) internal pure returns (uint) {
        return a > b ? a : b;
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

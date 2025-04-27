pragma solidity ^0.8.0;

contract AgreementContract {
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
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public assignDate;
    uint public changeControlDate;
    bool public partyAControlChangeOccurred;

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
    event StateTransition(State, State);

    constructor() {
        currentState = State.draft;
        partyA = payable(msg.sender);
        partyB = payable(msg.sender);
        partyAName = "Hydraspin";
        partyBName = "BESTEV MANAGEMENT, LLC";
        agreementStartDate = uint(keccak256(abi.encodePacked("2019-11-12"))) * 1 seconds; // assuming the timestamp is in seconds
        territory = "US";
        expectedCustomerLocations = 25;
        expectedBarrelsPerYear = 7500;
        renewalPeriod = 5 * 365 days;
        terminationNoticePeriod = 120 days;
        paymentCalculationPeriod = 18 * 30 days;
        revenueShareInitial = 7.5 * 10**16; // assuming 7.5% as a decimal value
        revenueShareSubsequent = 15 * 10**16; // assuming 15% as a decimal value
        assignmentAllowed = false;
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
        emit sign_contract_by_party();
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > executionDate + renewalPeriod, "Renewal period not reached.");
        require(!isTerminated, "Contract is terminated.");
        isRenewed = true;
        emit contract_renewal_check();
    }

    function annualPerformanceReview(uint customerLocations, uint[] calldata clientBarrels) public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > nextPerformanceCheckDate, "Performance check not due.");
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }
        require(customerLocations >= expectedCustomerLocations, "Customer locations not met.");
        for (uint i = 0; i < clientBarrels.length; i++) {
            require(clientBarrels[i] > expectedBarrelsPerYear, "Client barrels not met.");
        }
        nextPerformanceCheckDate = block.timestamp + 12 * 30 days;
        emit annual_performance_review();
    }

    function annualPerformanceReviewFailed(uint customerLocations, uint[] calldata clientBarrels) public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > nextPerformanceCheckDate, "Performance check not due.");
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }
        require(customerLocations < expectedCustomerLocations || !checkAllClientBarrels(clientBarrels, expectedBarrelsPerYear), "Performance check passed.");
        terminationNoticeDate = block.timestamp;
        currentState = State.terminated;
        emit annual_performance_review_failed();
        emit StateTransition(State.active, State.terminated);
    }

    function productInstallationProfit(uint[] calldata netProfits) public {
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
        emit product_installation_profit();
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
        require(partyAControlChangeOccurred, "Change of control not occurred.");
        uint oneTimePayment = calculateOneTimePayment(last18monthsNetProfit, last30daysNetProfit);
        safeTransfer(payable(partyB), oneTimePayment);
        currentState = State.terminated;
        emit once_payment_on_change();
        emit StateTransition(State.active, State.terminated);
    }

    function acquireApprovalAssign(bool assignmentAllowedInput) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        assignmentAllowed = assignmentAllowedInput;
        emit acquire_approval_assign();
    }

    function assignSubcontractors(string calldata subcontractor) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(assignmentAllowed, "Assignment not allowed.");
        assignDate = block.timestamp;
        partyAName = subcontractor;
        emit assign_subcontractors();
    }

    function terminateNotification() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        terminationNoticeDate = block.timestamp;
        emit terminate_notification();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination notice period not reached.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function checkAllClientBarrels(uint[] memory clientBarrels, uint expected) internal pure returns (bool) {
        for (uint i = 0; i < clientBarrels.length; i++) {
            if (clientBarrels[i] <= expected) {
                return false;
            }
        }
        return true;
    }

    function calculateRevenue(uint[] memory netProfits, uint revenueShare) internal pure returns (uint) {
        uint revenue = 0;
        for (uint i = 0; i < netProfits.length; i++) {
            revenue += netProfits[i] * revenueShare / 10**18;
        }
        return revenue;
    }

    function calculateOneTimePayment(uint last18monthsNetProfit, uint last30daysNetProfit) internal pure returns (uint) {
        return last18monthsNetProfit > last30daysNetProfit * 18 ? last18monthsNetProfit : last30daysNetProfit * 18;
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success,) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

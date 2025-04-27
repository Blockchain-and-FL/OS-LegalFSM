pragma solidity ^0.8.0;

contract DistributionAgreement {

    enum State { draft, active, terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
        bool controlChangeOccurred;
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
    uint256 public revenueShareInitial; // Percentage represented as an integer, e.g., 75 for 7.5%
    uint256 public revenueShareSubsequent; // Percentage represented as an integer
    bool public assignmentAllowed;
    uint256 public executionDate;
    uint256 public nextPerformanceCheckDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public changeControlDate;
    uint256 public assignDate;


    event StateTransition(State from, State to);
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
    event make_payment();


    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA.name = "Hydraspin";
        partyB.name = "BESTEV MANAGEMENT, LLC";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        agreementStartDate = 1573536000; // "2019-11-12"
        territory = "US";
        expectedCustomerLocations = 25;
        expectedBarrelsPerYear = 7500;
        renewalPeriod = 5 * 365 days;
        terminationNoticePeriod = 120 days;
        paymentCalculationPeriod = 18 * 30 days;
        revenueShareInitial = 75; // 7.5%
        revenueShareSubsequent = 150; // 15%
        currentState = State.draft;
    }


    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

    function signContractByParty() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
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
        require(block.timestamp >= executionDate + renewalPeriod && !isTerminated, "Renewal conditions not met.");
        isRenewed = true;
        emit contract_renewal_check();
    }

    function annualPerformanceReview(uint256 customerLocations, uint256[] memory clientBarrels) public {
        require(currentState == State.active, "Invalid state transition.");
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }
        require(block.timestamp > nextPerformanceCheckDate, "Performance review period not yet reached.");
        require(customerLocations >= expectedCustomerLocations, "Customer locations below expected.");
        for (uint256 i = 0; i < clientBarrels.length; i++) {
            require(clientBarrels[i] > expectedBarrelsPerYear, "Barrel volume below expected.");
        }
        nextPerformanceCheckDate = nextPerformanceCheckDate + 12 * 30 days;
        emit annual_performance_review();
    }

    function annualPerformanceReviewFailed(uint256 customerLocations, uint256[] memory clientBarrels) public {
        require(currentState == State.active, "Invalid state transition.");
         if (isRenewed) {
            expectedCustomerLocations = 50;
        }
        require(block.timestamp > nextPerformanceCheckDate, "Performance review period not yet reached.");
        require(customerLocations < expectedCustomerLocations || !allBarrelsGreaterThanExpected(clientBarrels), "Performance criteria met.");
        terminationNoticeDate = block.timestamp;
        currentState = State.terminated;
        emit annual_performance_review_failed();
        emit StateTransition(State.active, State.terminated);
    }

    function allBarrelsGreaterThanExpected(uint256[] memory clientBarrels) internal view returns (bool) {
        for (uint256 i = 0; i < clientBarrels.length; i++) {
            if (clientBarrels[i] <= expectedBarrelsPerYear) {
                return false;
            }
        }
        return true;
    }


    function productInstallationProfit(uint256[] memory _netProfits) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        netProfits = _netProfits;
        uint256 totalRevenueShare = 0;
        for (uint256 i = 0; i < _netProfits.length; i++) {
            uint256 revenueSharePercentage = i < 10 ? revenueShareInitial : revenueShareSubsequent;
            totalRevenueShare += (_netProfits[i] * revenueSharePercentage) / 1000;
        }
        safeTransfer(partyB.wallet, totalRevenueShare);
        emit product_installation_profit();
    }

    function changeOfControlOccur() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        partyA.controlChangeOccurred = true;
        changeControlDate = block.timestamp;
        isTerminated = true;
        emit change_of_control_occur();
    }

    function oncePaymentOnChange(uint256 last18monthsNetProfit, uint256 last30daysNetProfit) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(partyA.controlChangeOccurred, "No change of control occurred.");

        uint256 oneTimePayment = last18monthsNetProfit > last30daysNetProfit * 18 ? last18monthsNetProfit : last30daysNetProfit * 18;
        safeTransfer(partyB.wallet, oneTimePayment);
        currentState = State.terminated;
        emit once_payment_on_change();
        emit StateTransition(State.active, State.terminated);

    }

    function acquireApprovalAssign(bool _assignmentAllowed) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        assignmentAllowed = _assignmentAllowed;
        emit acquire_approval_assign();
    }


    function assignSubcontractors(address payable subcontractor) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(assignmentAllowed, "Assignment not allowed.");
        assignDate = block.timestamp;
        partyA.wallet = subcontractor;
        partyA.name = ""; // Assuming name is not available for subcontractor
        emit assign_subcontractors();
    }

    function terminateNotification() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        terminationNoticeDate = block.timestamp;
        emit terminate_notification();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination period not yet reached.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }
}
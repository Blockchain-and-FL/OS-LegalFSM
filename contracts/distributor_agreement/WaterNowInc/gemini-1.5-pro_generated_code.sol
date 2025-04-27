pragma solidity ^0.8.0;

contract ContractAgreement {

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
    uint256 public revenueShareInitial; // Represented as basis points (e.g., 750 for 7.5%)
    uint256 public revenueShareSubsequent; // Represented as basis points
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
        agreementStartDate = block.timestamp; // Placeholder - should be set to the actual agreement start date
        territory = "US";
        expectedCustomerLocations = 25;
        expectedBarrelsPerYear = 7500;
        renewalPeriod = 5 * 365 days;
        terminationNoticePeriod = 120 days;
        paymentCalculationPeriod = 18 * 30 days;
        revenueShareInitial = 750; // 7.5%
        revenueShareSubsequent = 1500; // 15%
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

        require(block.timestamp > nextPerformanceCheckDate, "Performance review period not reached.");
        require(customerLocations >= expectedCustomerLocations, "Insufficient customer locations.");

         for (uint256 i = 0; i < clientBarrels.length; i++) {
            require(clientBarrels[i] > expectedBarrelsPerYear, "Barrel requirement not met.");
        }

        nextPerformanceCheckDate = nextPerformanceCheckDate + 12 * 30 days;
        emit annual_performance_review();
    }

    function annualPerformanceReviewFailed(uint256 customerLocations, uint256[] memory clientBarrels) public {
        require(currentState == State.active, "Invalid state transition.");

        if (isRenewed) {
            expectedCustomerLocations = 50;
        }

        require(block.timestamp > nextPerformanceCheckDate, "Performance review period not reached.");
        //Check at least one, but solidity doesn't have `some`
        bool atLeastOneFailed = false;
        for (uint256 i = 0; i < clientBarrels.length; i++){
            if (clientBarrels[i] <= expectedBarrelsPerYear){
                atLeastOneFailed = true;
                break;
            }
        }
        require(customerLocations < expectedCustomerLocations || atLeastOneFailed, "Performance review conditions not met for failure.");


        terminationNoticeDate = block.timestamp;
        currentState = State.terminated;
        emit annual_performance_review_failed();
        emit StateTransition(State.active, State.terminated);
    }

    function productInstallationProfit(uint256[] memory _netProfits) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        netProfits = _netProfits;


        uint256 revenueShare;
        for (uint i = 0; i < _netProfits.length; i++) {

            if (i < 10) {
                 revenueShare = (_netProfits[i] * revenueShareInitial) / 10000;

            } else {
                 revenueShare = (_netProfits[i] * revenueShareSubsequent) / 10000;
            }
           safeTransfer(partyB.wallet, revenueShare);
        }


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

        uint256 oneTimePayment = last18monthsNetProfit > (last30daysNetProfit * 18) ? last18monthsNetProfit : (last30daysNetProfit * 18);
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
        partyA.wallet = subcontractor; // Assuming partyA.name doesn't need updating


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
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination notice period not passed.");


        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
         emit StateTransition(State.active, State.terminated);
    }
}
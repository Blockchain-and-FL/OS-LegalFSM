pragma solidity ^0.8.0;

contract Agreement {

    struct Party {
        string name;
        bool signed;
        bool controlChangeOccurred;
    }

    Party public partyA;
    Party public partyB;

    string public agreementStartDate;
    string public territory;
    uint256 public expectedCustomerLocations;
    uint256 public expectedBarrelsPerYear;
    uint256[] public clientBarrel;
    uint256[] public netProfits;
    uint256 public renewalPeriod = 5 * 365 days;
    uint256 public terminationNoticePeriod = 120 days;
    uint256 public paymentCalculationPeriod = 18 * 30 days;
    uint256 public revenueShareInitial = 75; // Representing 7.5% - multiplied by 10 for precision
    uint256 public revenueShareSubsequent = 150;  // Representing 15% - multiplied by 10 for precision

    bool public assignmentAllowed;
    bool public isTerminated;
    bool public isRenewed;

    uint256 public executionDate;
    uint256 public nextPerformanceCheckDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public changeControlDate;
    uint256 public assignDate;



    enum State { Draft, Active, Terminated }
    State public currentState;

    event StateChanged(State newState);
    event ContractSigned(address indexed by_);
    event PerformanceReviewCompleted();
    event PerformanceReviewFailed();
    event ProductInstallationProfit(uint256 profit);
    event ChangeOfControlOccurred();
    event OneTimePaymentOnChange(uint256 payment);
    event AcquireApprovalAssign(bool allowed);
    event AssignSubcontractors(string newPartyAName);
    event TerminateNotification();
    event TerminateAgreement();



    constructor() {
        partyA.name = "Hydraspin";
        partyB.name = "BESTEV MANAGEMENT, LLC";
        agreementStartDate = "2019-11-12";
        territory = "US";
        expectedCustomerLocations = 25;
        expectedBarrelsPerYear = 7500;
        currentState = State.Draft;
    }


    modifier onlyParty(address _partyAddress) {
         require(_partyAddress == address(this) || msg.sender == address(this) , "Unauthorized access."); // Simplified authorization, requires improvement in a real-world scenario.
        _; 
    }
 
    function signContractByParty() external onlyParty(msg.sender)  {
        require(currentState == State.Draft, "Invalid state");

        if (msg.sender == address(this)) { //Emulating Party A actions. Replace with proper identification in a real-world application.
             partyA.signed = true;
        }

        if (msg.sender == address(this)) { //Emulating Party B actions. Replace with proper identification in a real-world application.
              partyB.signed = true;
        }


        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            nextPerformanceCheckDate = executionDate + (12 * 30 days);
            currentState = State.Active;
            emit StateChanged(State.Active);
        }
         emit ContractSigned(msg.sender);
    }

    function contractRenewalCheck() external {
        require(currentState == State.Active, "Invalid state");
        require(block.timestamp > executionDate + renewalPeriod && !isTerminated, "Renewal conditions not met");

        isRenewed = true;
    }

    function annualPerformanceReview(uint256 customerLocations, uint256[] memory clientBarrels) external  {
        require(currentState == State.Active, "Invalid state");
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }

        require(block.timestamp > nextPerformanceCheckDate, "Performance review period not reached");
        require(customerLocations >= expectedCustomerLocations, "Customer locations below expectation");
        for (uint256 i = 0; i < clientBarrels.length; i++) {
            require(clientBarrels[i] > expectedBarrelsPerYear, "Barrel count below expectation");
        }

        nextPerformanceCheckDate = nextPerformanceCheckDate + (12 * 30 days);
        emit PerformanceReviewCompleted();
    }

    function annualPerformanceReviewFailed(uint256 customerLocations, uint256[] memory clientBarrels) external {
        require(currentState == State.Active, "Invalid state");

        if (isRenewed) {
            expectedCustomerLocations = 50;
        }

        require(block.timestamp > nextPerformanceCheckDate, "Performance review not due yet.");
        require(customerLocations < expectedCustomerLocations || checkClientBarrels(clientBarrels) == false, "Performance is acceptable.");

        terminationNoticeDate = block.timestamp;
        currentState = State.Terminated;
        emit StateChanged(State.Terminated);
        emit PerformanceReviewFailed();
    }

    function checkClientBarrels(uint[] memory clientBarrels) internal view returns(bool) {
         for (uint256 i = 0; i < clientBarrels.length; i++) {
            if(clientBarrels[i] <= expectedBarrelsPerYear) { return false;}
        }

        return true;
    }



    function productInstallationProfit(uint256[] calldata _netProfits) external onlyParty(address(this)) {  //Simplified actor check. It should be adapted for a real-world application.
         require(currentState == State.Active, "Invalid state");
        netProfits = _netProfits; // Update the net profits array.  

        uint256 totalRevenueShare = 0;
        for (uint256 i=0; i < _netProfits.length; i++) {
                 uint256 revenueSharePercentage = i < 10 ? revenueShareInitial : revenueShareSubsequent;
                 totalRevenueShare += (_netProfits[i] * revenueSharePercentage) / 1000;  // Dividing by 1000 to account for the precision multiplication
        }

            // Placeholder, replace with actual transfer logic in a real application
        emit ProductInstallationProfit(totalRevenueShare);

    }


    function changeOfControlOccur() external onlyParty(address(this)) {
        require(currentState == State.Active, "Invalid state");

        partyA.controlChangeOccurred = true;
        changeControlDate = block.timestamp;
        isTerminated = true; // Directly terminate
        currentState = State.Terminated;
        emit StateChanged(State.Terminated);
        emit ChangeOfControlOccurred(); 
    }



    function oncePaymentOnChange(uint256 last18monthsNetProfit, uint256 last30daysNetProfit) external onlyParty(address(this))   {
         require(currentState == State.Active, "Invalid state");
        require(partyA.controlChangeOccurred, "No change of control occurred");


        uint256 oneTimePayment = last18monthsNetProfit > (last30daysNetProfit * 18) ? last18monthsNetProfit : (last30daysNetProfit * 18);

          // Placeholder, replace with actual transfer logic in a real application
        emit OneTimePaymentOnChange(oneTimePayment);

        currentState = State.Terminated;
       emit StateChanged(State.Terminated);
    }

    function acquireApprovalAssign(bool _assignmentAllowed) external onlyParty(address(this)) {
        require(currentState == State.Active, "Invalid state");
        assignmentAllowed = _assignmentAllowed;
        emit AcquireApprovalAssign(_assignmentAllowed);

    }

    function assignSubcontractors(string calldata subcontractor) external onlyParty(msg.sender) {
        require(currentState == State.Active, "Invalid state");
        require(assignmentAllowed, "Assignment not allowed");

        assignDate = block.timestamp;
        partyA.name = subcontractor;
         emit AssignSubcontractors(subcontractor);
    }



    function terminateNotification() external  onlyParty(msg.sender) {
        require(currentState == State.Active, "Invalid state");

         terminationNoticeDate = block.timestamp;
        emit TerminateNotification();

    }



    function terminateAgreement() external {
        require(currentState == State.Active, "Invalid state");
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination notice period not over");


        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateChanged(State.Terminated);
        emit TerminateAgreement();

    }
}
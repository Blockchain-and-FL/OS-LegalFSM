// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { Draft, Active, Terminated }
    State public currentState;

    address public partyA;
    address public partyB;

    struct Party {
        string name;
        bool signed;
        bool controlChangeOccurred;
        address wallet;
    }
    
    Party public partyADetails;
    Party public partyBDetails;

    uint256 public agreementStartDate;
    string public territory;
    uint256 public expectedCustomerLocations;
    uint256 public expectedBarrelsPerYear;
    uint256[] public clientBarrel;
    uint256[] public netProfits;
    uint256 public renewalPeriod = 5 * 365 days;
    uint256 public terminationNoticePeriod = 120 days;
    bool public isTerminated;
    bool public isRenewed;
    uint256 public paymentCalculationPeriod = 18 * 30 days;
    uint256 public revenueShareInitial = 75; // 7.5 * 10
    uint256 public revenueShareSubsequent = 150; // 15 * 10
    bool public assignmentAllowed;

    uint256 public executionDate;
    uint256 public nextPerformanceCheckDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public changeControlDate;

    event StateTransition(State fromState, State toState);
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

    modifier onlyParty(string memory partyName) {
        require(
            (keccak256(abi.encodePacked(partyName)) == keccak256(abi.encodePacked(partyADetails.name)) && msg.sender == partyADetails.wallet) ||
            (keccak256(abi.encodePacked(partyName)) == keccak256(abi.encodePacked(partyBDetails.name)) && msg.sender == partyBDetails.wallet),
            "Unauthorized action by actor"
        );
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyADetails.wallet || msg.sender == partyBDetails.wallet, "Unauthorized party.");
        _;
    }

    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        partyADetails = Party("Hydraspin", false, false, _partyA);
        partyBDetails = Party("BESTEV MANAGEMENT, LLC", false, false, _partyB);
        agreementStartDate = block.timestamp; // Example initialization
        territory = "US";
        expectedCustomerLocations = 25;
        expectedBarrelsPerYear = 7500;
        currentState = State.Draft;
    }

    function signContractByParty() public onlyEitherParty {
        require(currentState == State.Draft, "Invalid state transition.");

        if (msg.sender == partyADetails.wallet) {
            partyADetails.signed = true;
        }else if (msg.sender == partyBDetails.wallet) {
            partyBDetails.signed = true;
        }
        if (partyADetails.signed && partyBDetails.signed) {
            executionDate = block.timestamp;
            nextPerformanceCheckDate = executionDate + 12 * 30 days;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

        emit SignContractByParty();
    }

    function contractRenewalCheck() public {
        require(currentState == State.Active, "Invalid state.");
        require(block.timestamp > executionDate + renewalPeriod, "Renewal period not reached.");
        require(!isTerminated, "Contract is terminated.");

        isRenewed = true;

        emit ContractRenewalCheck();
    }

    function annualPerformanceReview(uint256 customerLocations, uint256[] memory clientBarrels) public {
        require(currentState == State.Active, "Invalid state.");
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }

        require(block.timestamp > nextPerformanceCheckDate, "Performance check date not reached.");
        require(customerLocations >= expectedCustomerLocations, "Customer locations not adequate.");

        for (uint256 i = 0; i < clientBarrels.length; i++) {
            require(clientBarrels[i] > expectedBarrelsPerYear, "Client barrels not adequate.");
        }

        nextPerformanceCheckDate += 12 * 30 days;

        emit AnnualPerformanceReview();
    }

    function annualPerformanceReviewFailed(uint256 customerLocations, uint256[] memory clientBarrels) public {
        require(currentState == State.Active, "Invalid state.");
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }

        require(block.timestamp > nextPerformanceCheckDate, "Performance check date not reached.");
        require(
            customerLocations < expectedCustomerLocations ||
            !isAllGreaterThan(clientBarrels, expectedBarrelsPerYear),
            "Conditions not met for termination."
        );

        terminationNoticeDate = block.timestamp;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
        emit AnnualPerformanceReviewFailed();
    }

    function productInstallationProfit(uint256[] memory _netProfits) public onlyParty(partyADetails.name) {
        require(currentState == State.Active, "Invalid state.");
        
        uint256 revenueShare;
        if (netProfits.length < 10) {
            revenueShare = revenueShareInitial;
        } else {
            revenueShare = revenueShareSubsequent;
        }

        uint256 totalShare;
        for (uint256 i = 0; i < _netProfits.length; i++) {
            totalShare += (_netProfits[i] * revenueShare) / 1000;
        }

        safeTransfer(payable(partyBDetails.wallet), totalShare);
        emit ProductInstallationProfit();
    }

    function changeOfControlOccur() public onlyParty(partyADetails.name) {
        require(currentState == State.Active, "Invalid state.");
        
        partyADetails.controlChangeOccurred = true;
        changeControlDate = block.timestamp;
        isTerminated = true;
        emit ChangeOfControlOccur();
    }

    function oncePaymentOnChange(uint256 last18monthsNetProfit, uint256 last30daysNetProfit) public onlyParty(partyADetails.name) {
        require(currentState == State.Active, "Invalid state.");
        require(partyADetails.controlChangeOccurred, "Control change did not occur.");

        uint256 oneTimePayment = max(last18monthsNetProfit, last30daysNetProfit * 18);

        safeTransfer(payable(partyBDetails.wallet), oneTimePayment);

        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
        emit OncePaymentOnChange();
    }

    function acquireApprovalAssign(bool _assignmentAllowed) public onlyParty(partyADetails.name) {
        assignmentAllowed = _assignmentAllowed;
        emit AcquireApprovalAssign();
    }

    function assignSubcontractors(string memory subcontractor) public onlyParty(partyBDetails.name) {
        require(assignmentAllowed, "Assignment not allowed.");
        
        changeControlDate = block.timestamp;
        partyADetails.name = subcontractor;

        emit AssignSubcontractors();
    }

    function terminateNotification() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state.");
        
        terminationNoticeDate = block.timestamp;
        emit TerminateNotification();
    }
    
    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state.");
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination notice period not reached.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;

        emit StateTransition(State.Active, State.Terminated);
        emit TerminateAgreement();
    }

    function safeTransfer(address payable _to, uint256 _amount) internal {
        require(address(this).balance >= _amount, "Insufficient balance.");
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

    function isAllGreaterThan(uint256[] memory _array, uint256 _value) internal pure returns (bool) {
        for (uint256 i = 0; i < _array.length; i++) {
            if (_array[i] <= _value) {
                return false;
            }
        }
        return true;
    }

    function max(uint256 a, uint256 b) internal pure returns (uint256) {
        return a >= b ? a : b;
    }
}

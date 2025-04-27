pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    uint private executionDate;
    uint private nextPerformanceCheckDate;
    uint private terminationNoticeDate;
    uint private terminationDate;
    bool private isTerminated;
    bool private isRenewed;
    uint private expectedCustomerLocations;
    uint private expectedBarrelsPerYear;
    uint[] private clientBarrel;
    uint[] private netProfits;
    uint private renewalPeriod;
    uint private terminationNoticePeriod;
    uint private paymentCalculationPeriod;
    uint private revenueShareInitial;
    uint private revenueShareSubsequent;
    bool private assignmentAllowed;
    address private subcontractor;
    uint private assignDate;
    bool private partyAControlChangeOccurred;
    uint private changeControlDate;

    // Events
    event SignContract(address indexed party);
    event ContractRenewal();
    event AnnualPerformanceReview(uint customerLocations, uint[] clientBarrels);
    event AnnualPerformanceReviewFailed(uint customerLocations, uint[] clientBarrels);
    event ProductInstallationProfit(uint[] netProfits);
    event ChangeOfControlOccurred();
    event OncePaymentOnChange(uint last18monthsNetProfit, uint last30daysNetProfit);
    event AcquireApprovalAssign(bool assignmentAllowed);
    event AssignSubcontractors(address subcontractor);
    event TerminateNotification();
    event TerminateAgreement();

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only party A can perform this action");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only party B can perform this action");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only either party can perform this action");
        _;
    }

    // Constructor
    constructor() {
        partyA = address("Hydraspin");
        partyB = address("BESTEV MANAGEMENT, LLC");
        partyASigned = false;
        partyBSigned = false;
        expectedCustomerLocations = 25;
        expectedBarrelsPerYear = 7500;
        renewalPeriod = 5 * 365 days;
        terminationNoticePeriod = 120 days;
        paymentCalculationPeriod = 18 * 30 days;
        revenueShareInitial = 7.5 * 10**16; // 7.5% in wei
        revenueShareSubsequent = 15 * 10**16; // 15% in wei
        assignmentAllowed = false;
    }

    // State transitions
    function signContract() public {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            nextPerformanceCheckDate = executionDate + 12 * 30 days;
        }
        emit SignContract(msg.sender);
    }

    function contractRenewalCheck() public {
        require(block.timestamp > executionDate + renewalPeriod, "Renewal period not reached");
        require(!isTerminated, "Contract is terminated");
        isRenewed = true;
        emit ContractRenewal();
    }

    function annualPerformanceReview(uint customerLocations, uint[] memory clientBarrels) public {
        require(block.timestamp > nextPerformanceCheckDate, "Performance check date not reached");
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }
        require(customerLocations >= expectedCustomerLocations, "Customer locations not met");
        require(checkClientBarrels(clientBarrels), "Client barrels not met");
        nextPerformanceCheckDate = nextPerformanceCheckDate + 12 * 30 days;
        emit AnnualPerformanceReview(customerLocations, clientBarrels);
    }

    function annualPerformanceReviewFailed(uint customerLocations, uint[] memory clientBarrels) public {
        require(block.timestamp > nextPerformanceCheckDate, "Performance check date not reached");
        if (isRenewed) {
            expectedCustomerLocations = 50;
        }
        require(customerLocations < expectedCustomerLocations || !checkClientBarrels(clientBarrels), "Performance review not failed");
        terminationNoticeDate = block.timestamp;
        emit AnnualPerformanceReviewFailed(customerLocations, clientBarrels);
    }

    function productInstallationProfit(uint[] memory netProfits) public onlyPartyA {
        uint revenueShare;
        if (clientBarrel.length < 10) {
            revenueShare = revenueShareInitial;
        } else {
            revenueShare = revenueShareSubsequent;
        }
        // Calculate revenue share and transfer to party B
        // ...
        emit ProductInstallationProfit(netProfits);
    }

    function changeOfControlOccur() public onlyPartyA {
        partyAControlChangeOccurred = true;
        changeControlDate = block.timestamp;
        isTerminated = true;
        emit ChangeOfControlOccurred();
    }

    function oncePaymentOnChange(uint last18monthsNetProfit, uint last30daysNetProfit) public onlyPartyA {
        require(partyAControlChangeOccurred, "Change of control not occurred");
        uint oneTimePayment = max(last18monthsNetProfit, last30daysNetProfit * 18);
        // Transfer payment to party B
        // ...
        emit OncePaymentOnChange(last18monthsNetProfit, last30daysNetProfit);
    }

    function acquireApprovalAssign(bool assignmentAllowed) public onlyPartyA {
        this.assignmentAllowed = assignmentAllowed;
        emit AcquireApprovalAssign(assignmentAllowed);
    }

    function assignSubcontractors(address subcontractor) public onlyPartyB {
        require(assignmentAllowed, "Assignment not allowed");
        assignDate = block.timestamp;
        partyA = subcontractor;
        emit AssignSubcontractors(subcontractor);
    }

    function terminateNotification() public onlyEitherParty {
        terminationNoticeDate = block.timestamp;
        emit TerminateNotification();
    }

    function terminateAgreement() public {
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod, "Termination notice period not reached");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit TerminateAgreement();
    }

    // Helper functions
    function checkClientBarrels(uint[] memory clientBarrels) internal pure returns (bool) {
        for (uint i = 0; i < clientBarrels.length; i++) {
            if (clientBarrels[i] <= expectedBarrelsPerYear) {
                return false;
            }
        }
        return true;
    }

    function max(uint a, uint b) internal pure returns (uint) {
        return a > b ? a : b;
    }
}

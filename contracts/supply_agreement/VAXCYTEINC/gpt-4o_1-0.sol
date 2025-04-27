// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    address payable public partyA = payable(0x...); // Address should be replaced with actual address
    address payable public partyB = payable(0x...);

    bool public partyASigned = false;
    bool public partyBSigned = false;
    uint public contractEffectiveDate = 1527552000; // UNIX timestamp for 2018-05-29
    uint public contractEndDate = 1627689600; // UNIX timestamp for 2021-07-31
    uint public terminationNoticePeriod = 60 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public alternativeSupplierApproved = false;
    bool public priorityAllocation = false;
    uint public minimumCapacity = 10000;
    bool public productQualityStatus = true;
    uint public auditStatus;
    bool[2] public insuranceStatus = [true, true];
    string public violationDetails = "";
    bool public isTerminated = false;
    uint public penaltyCompensation = 0;

    event SignAgreement();
    event ContractRenewed();
    event TerminationNotified();
    event EarlyTermination();
    event PriorityCapacityAllocated();
    event AlternativeSupplierApproved();
    event AuditConducted();
    event ProductQualityViolation();
    event InsuranceStatusUpdated();
    event LateProductSupply();
    event CompensationTransferred();
    event StateTransition(State from, State to);

    modifier onlyPartyA() {
        require(msg.sender == partyA, "Unauthorized: Only partyA");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Unauthorized: Only partyB");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized: Not a participating party");
        _;
    }

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public onlyEitherParty {
        require(currentState == State.Draft, "Invalid state for signing.");
        
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }

        if (partyASigned && partyBSigned && block.timestamp >= contractEffectiveDate && block.timestamp <= contractEndDate) {
            emit SignAgreement();
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck(uint renewPeriod) public onlyEitherParty {
        require(currentState == State.Active, "Invalid state for renewal check.");
        require(block.timestamp > contractEndDate && !isTerminated, "Renewal check not allowed.");

        contractEndDate += renewPeriod;
        emit ContractRenewed();
    }

    function notifyTermination() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state for termination notification.");
        require(block.timestamp + terminationNoticePeriod < contractEndDate, "Cannot notify termination after notice period.");

        terminationNoticeDate = block.timestamp;
        emit TerminationNotified();
    }

    function earlyTermination() public onlyPartyA {
        require(currentState == State.Active, "Invalid state for early termination.");
        require(block.timestamp < contractEndDate && terminationNoticeDate != 0, "Cannot terminate early.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit EarlyTermination();
        emit StateTransition(State.Active, State.Terminated);
    }

    function allocatePriorityCapacity(uint capacity) public onlyPartyB {
        require(currentState == State.Active, "Invalid state for priority allocation.");
        require(capacity > minimumCapacity && !priorityAllocation, "Priority allocation not allowed.");

        priorityAllocation = true;
        emit PriorityCapacityAllocated();
    }

    function approveAlternativeSupplier() public onlyPartyB {
        require(currentState == State.Active, "Invalid state for alternative supplier approval.");
        
        alternativeSupplierApproved = true;
        emit AlternativeSupplierApproved();
    }

    function conductAudit(uint newAuditStatus) public onlyPartyA {
        require(currentState == State.Active, "Invalid state for audit.");

        auditStatus = newAuditStatus;
        emit AuditConducted();
    }

    function productQualityViolation() public onlyEitherParty {
        require(currentState == State.Active, "Invalid state for quality violation.");
        require(!productQualityStatus, "Product quality is acceptable.");

        violationDetails = "Product quality does not meet agreement";
        currentState = State.Violated;
        emit ProductQualityViolation();
        emit StateTransition(State.Active, State.Violated);
    }

    function updateInsuranceStatus(bool[2] memory newInsuranceStatus) public onlyEitherParty {
        require(currentState == State.Active, "Invalid state for insurance update.");

        if (msg.sender == partyA) {
            insuranceStatus[0] = newInsuranceStatus[0];
        } else if (msg.sender == partyB) {
            insuranceStatus[1] = newInsuranceStatus[1];
        }
        emit InsuranceStatusUpdated();
    }

    function lateProductSupplyA(uint penaltyAmount, string memory penaltyDetails, uint agreedDeliveryDate) public onlyPartyA {
        require(currentState == State.Active, "Invalid state for late product supply.");
        require(block.timestamp > agreedDeliveryDate, "Product supply is on time.");

        penaltyCompensation = penaltyAmount;
        emit LateProductSupply();
        // Notify partyB of compensation update (can use emit or another function call to notify)
    }

    function lateProductSupplyB() public onlyPartyB {
        require(currentState == State.Active, "Invalid state for product supply compensation.");
        require(penaltyCompensation != 0, "No compensation to transfer.");

        uint compensationAmount = penaltyCompensation;
        penaltyCompensation = 0;

        partyA.transfer(compensationAmount);
        require(address(this).balance >= compensationAmount, "Transfer failed.");
        emit CompensationTransferred();
    }
}
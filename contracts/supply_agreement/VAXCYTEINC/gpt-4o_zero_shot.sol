// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    // Enum for the states
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    // Parties involved in the contract
    address public partyA = 0xAcB1234567890123456789012345678901234567; // Replace with actual address
    address public partyB = 0xBac2345678901234567890123456789012345678; // Replace with actual address

    // Initial contract parameters
    string public partyAName = "SutroVax";
    string public partyBName = "Sutro";
    bool public partyASigned = false;
    bool public partyBSigned = false;
    uint public contractEffectiveDate = 1527552000; // 2018-05-29 in unix timestamp
    uint public contractEndDate = 1627689600; // 2021-07-31 in unix timestamp
    uint public terminationNoticePeriod = 60 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public alternativeSupplierApproved = false;
    bool public priorityAllocation = false;
    uint public minimumCapacity = 10000;
    bool public productQualityStatus = true;
    bool[] public insuranceStatus = [true, true];
    string public violationDetails;
    bool public isTerminated = false;
    uint public penaltyCompensation;
    bool public isRenewed = false;
    uint public compensationAmount;

    // Events
    event AgreementSigned(address indexed signer);
    event SignDateRecorded(uint indexed date);
    event ContractRenewed(uint indexed newEndDate);
    event TerminationNoticeRecorded(uint indexed noticeDate);
    event TerminationExecuted(uint indexed terminationDate);
    event PriorityAllocated();
    event AlternativeSupplierApproved();
    event AuditConducted(bool auditStatus);
    event ProductQualityViolated(string details);
    event InsuranceStatusUpdated(bool[] newStatus);
    event PenaltyCompensationUpdated(uint amount, string details);
    event CompensationTransferred(uint amount);

    // Constructor to initialize the state
    constructor() {
        currentState = State.Draft;
    }

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only Party A can perform this action");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only Party B can perform this action");
        _;
    }

    modifier eitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only either party can perform this action");
        _;
    }

    // State Transitions

    // Draft state transitions
    function signAgreement() public eitherParty {
        require(currentState == State.Draft, "Can only sign in Draft state");
        if (msg.sender == partyA) {
            partyASigned = true;
            emit AgreementSigned(msg.sender);
        }
        if (msg.sender == partyB) {
            partyBSigned = true;
            emit AgreementSigned(msg.sender);
        }
        if (partyASigned && partyBSigned && block.timestamp >= contractEffectiveDate && block.timestamp <= contractEndDate) {
            currentState = State.Active;
            emit SignDateRecorded(block.timestamp);
        }
    }

    // Active state transitions
    function contractRenewalCheck(uint renewPeriod) public eitherParty {
        require(currentState == State.Active, "Contract must be Active");
        require(block.timestamp > contractEndDate && !isTerminated, "Contract not eligible for renewal");
        isRenewed = true;
        contractEndDate += renewPeriod;
        emit ContractRenewed(contractEndDate);
    }

    function notifyTermination() public eitherParty {
        require(currentState == State.Active, "Contract must be Active");
        require(block.timestamp <= (contractEndDate - terminationNoticePeriod), "Termination notice period expired");
        terminationNoticeDate = block.timestamp;
        emit TerminationNoticeRecorded(terminationNoticeDate);
    }

    function earlyTermination() public onlyPartyA {
        require(currentState == State.Active, "Contract must be Active");
        require(block.timestamp < contractEndDate && terminationNoticeDate != 0, "Early termination conditions not met");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminationExecuted(terminationDate);
    }

    function allocatePriorityCapacity(uint capacity) public onlyPartyB {
        require(currentState == State.Active, "Contract must be Active");
        require(capacity > minimumCapacity && !priorityAllocation, "Priority allocation conditions not met");
        priorityAllocation = true;
        emit PriorityAllocated();
    }

    function approveAlternativeSupplier() public onlyPartyB {
        require(currentState == State.Active, "Contract must be Active");
        alternativeSupplierApproved = true;
        emit AlternativeSupplierApproved();
    }

    function conductAudit(bool auditStatus) public onlyPartyA {
        require(currentState == State.Active, "Contract must be Active");
        insuranceStatus[0] = auditStatus;  // Assuming insurance status is relating to audits here as placeholder
        emit AuditConducted(auditStatus);
    }

    function productQualityViolation() public eitherParty {
        require(currentState == State.Active, "Contract must be Active");
        require(!productQualityStatus, "No product quality violation present");
        violationDetails = "Product quality does not meet agreement";
        currentState = State.Violated;
        emit ProductQualityViolated(violationDetails);
    }

    function updateInsuranceStatus(bool newInsuranceStatusPartyA, bool newInsuranceStatusPartyB) public eitherParty {
        require(currentState == State.Active, "Contract must be Active");
        if (msg.sender == partyA) {
            insuranceStatus[0] = newInsuranceStatusPartyA;
        } else if (msg.sender == partyB) {
            insuranceStatus[1] = newInsuranceStatusPartyB;
        }
        emit InsuranceStatusUpdated(insuranceStatus);
    }

    function lateProductSupply(uint penaltyAmount, string memory penaltyDetails, uint agreedDeliveryDate) public onlyPartyA {
        require(currentState == State.Active, "Contract must be Active");
        require(block.timestamp > agreedDeliveryDate, "Not eligible for late supply penalties");
        compensationAmount = penaltyAmount;
        emit PenaltyCompensationUpdated(penaltyAmount, penaltyDetails);
    }

    function claimCompensation() public onlyPartyB {
        require(currentState == State.Active, "Contract must be Active");
        require(compensationAmount > 0, "No compensation to claim");
        (bool success, ) = partyA.call{value: compensationAmount}("");
        require(success, "Transfer failed");
        emit CompensationTransferred(compensationAmount);
        compensationAmount = 0;
    }
}
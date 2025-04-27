pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    uint private contractEffectiveDate;
    uint private contractEndDate;
    uint private terminationNoticePeriod;
    uint private terminationNoticeDate;
    uint private terminationDate;
    bool private alternativeSupplierApproved;
    bool private priorityAllocation;
    uint private minimumCapacity;
    bool private productQualityStatus;
    string private auditStatus;
    bool[2] private insuranceStatus;
    string private violationDetails;
    bool private isTerminated;
    uint private penaltyCompensation;

    // Events
    event SignAgreement(address indexed party);
    event ContractRenewal(uint newEndDate);
    event NotifyTermination(uint terminationNoticeDate);
    event EarlyTermination(uint terminationDate);
    event AllocatePriorityCapacity(bool priorityAllocation);
    event ApproveAlternativeSupplier(bool approved);
    event ConductAudit(string auditStatus);
    event ProductQualityViolation(string violationDetails);
    event UpdateInsuranceStatus(bool[2] newInsuranceStatus);
    event LateProductSupply(uint penaltyAmount, string penaltyDetails);
    event CompensationUpdate(uint compensationAmount);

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
        partyA = address("SutroVax");
        partyB = address("Sutro");
        contractEffectiveDate = 1527552000; // 2018-05-29
        contractEndDate = 1625116800; // 2021-07-31
        terminationNoticePeriod = 60 days;
        minimumCapacity = 10000;
        productQualityStatus = true;
        insuranceStatus = [true, true];
    }

    // State transitions
    function signAgreement() public onlyEitherParty {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned && block.timestamp >= contractEffectiveDate) {
            contractEndDate = block.timestamp;
            emit SignAgreement(msg.sender);
        }
    }

    function contractRenewalCheck(uint renewPeriod) public onlyEitherParty {
        require(block.timestamp > contractEndDate && !isTerminated, "Contract renewal check failed");
        contractEndDate += renewPeriod;
        emit ContractRenewal(contractEndDate);
    }

    function notifyTermination() public onlyEitherParty {
        require(block.timestamp < contractEndDate - terminationNoticePeriod, "Termination notice period exceeded");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination(terminationNoticeDate);
    }

    function earlyTermination() public onlyPartyA {
        require(block.timestamp < contractEndDate && terminationNoticeDate != 0, "Early termination failed");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit EarlyTermination(terminationDate);
    }

    function allocatePriorityCapacity(uint capacity) public onlyPartyB {
        require(capacity > minimumCapacity && !priorityAllocation, "Priority allocation failed");
        priorityAllocation = true;
        emit AllocatePriorityCapacity(priorityAllocation);
    }

    function approveAlternativeSupplier() public onlyPartyB {
        alternativeSupplierApproved = true;
        emit ApproveAlternativeSupplier(alternativeSupplierApproved);
    }

    function conductAudit(string memory newAuditStatus) public onlyPartyA {
        auditStatus = newAuditStatus;
        emit ConductAudit(auditStatus);
    }

    function productQualityViolation() public onlyEitherParty {
        require(!productQualityStatus, "Product quality violation failed");
        violationDetails = "Product quality does not meet agreement";
        emit ProductQualityViolation(violationDetails);
    }

    function updateInsuranceStatus(bool[2] memory newInsuranceStatus) public onlyEitherParty {
        insuranceStatus = newInsuranceStatus;
        emit UpdateInsuranceStatus(insuranceStatus);
    }

    function lateProductSupply(uint penaltyAmount, string memory penaltyDetails, uint agreedDeliveryDate) public onlyPartyA {
        require(block.timestamp > agreedDeliveryDate, "Late product supply failed");
        penaltyCompensation = penaltyAmount;
        emit LateProductSupply(penaltyAmount, penaltyDetails);
    }

    function lateProductSupply() public onlyPartyB {
        require(penaltyCompensation != 0, "No compensation to transfer");
        payable(partyA).transfer(penaltyCompensation);
        penaltyCompensation = 0;
        emit CompensationUpdate(penaltyCompensation);
    }
}

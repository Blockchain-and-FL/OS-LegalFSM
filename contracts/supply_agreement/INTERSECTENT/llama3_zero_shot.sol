pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    uint private executionDate;
    uint private effectivePeriod;
    uint private terminationNoticePeriod;
    uint private terminationNoticeDate;
    uint private terminationDate;
    bool private isTerminated;
    bool private buyoutStatus;
    uint private buyoutAmount;
    bool private productInspectionStatus;
    uint private nonConformityNoticeDate;
    string private nonConformityDetails;
    bool private isRenewed;
    uint private endDate;
    bool private productReturnStatus;

    // Events
    event SignAgreement(address indexed party);
    event ContractRenewal();
    event TerminateAgreement();
    event NonConformingProductFound();
    event NonConformingProductNoticed();
    event NoObjectionFromCounterparty();
    event NotifyTermination();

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
        partyA = address("HOVIONE INTER AG");
        partyB = address("INTERSECT ENT, Inc.");
        executionDate = 1577836800; // 2020-01-20
        effectivePeriod = 5 * 365 days;
        terminationNoticePeriod = 60 days;
        buyoutAmount = 50000;
    }

    // State transitions
    function signAgreement() public onlyEitherParty {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            endDate = executionDate + effectivePeriod;
        }
        emit SignAgreement(msg.sender);
    }

    function contractRenewalCheck() public onlyEitherParty {
        require(block.timestamp > endDate && !isTerminated, "Contract renewal check failed");
        isRenewed = true;
        endDate += effectivePeriod;
        emit ContractRenewal();
    }

    function terminateAgreement(bool _buyoutStatus, uint _buyoutAmount) public onlyEitherParty {
        require(_buyoutStatus, "Buyout status must be true");
        terminationDate = block.timestamp;
        buyoutAmount = _buyoutAmount;
        isTerminated = true;
        emit TerminateAgreement();
        // Transfer buyout amount to another party
        payable(partyA == msg.sender ? partyB : partyA).transfer(_buyoutAmount);
    }

    function nonConformingProductFound(bool _productInspectionStatus) public onlyPartyB {
        require(_productInspectionStatus, "Product inspection status must be true");
        nonConformityNoticeDate = block.timestamp;
        nonConformityDetails = "Product doesn't meet specifications";
        emit NonConformingProductFound();
    }

    function nonConformingProductNoticed() public onlyPartyB {
        require(nonConformityNoticeDate != 0 && block.timestamp - nonConformityNoticeDate <= 30 days, "Non-conforming product notice failed");
        nonConformityNoticeDate = block.timestamp;
        emit NonConformingProductNoticed();
    }

    function noObjectionFromCounterparty() public onlyPartyA {
        require(block.timestamp - nonConformityNoticeDate >= 20 days, "No objection from counterparty failed");
        productReturnStatus = true;
        emit NoObjectionFromCounterparty();
    }

    function notifyTermination() public onlyEitherParty {
        require(block.timestamp + terminationNoticePeriod <= endDate, "Notify termination failed");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreementByNotice() public onlyEitherParty {
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Terminate agreement by notice failed");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit TerminateAgreement();
    }
}

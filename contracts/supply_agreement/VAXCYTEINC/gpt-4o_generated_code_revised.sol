// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    uint public contractEffectiveDate;
    uint public contractEndDate;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public alternativeSupplierApproved;
    bool public priorityAllocation;
    uint public minimumCapacity;
    bool public productQualityStatus;
    uint public auditStatus;
    bool[2] public insuranceStatus=[true,true];
    string public violationDetails;
    bool public isTerminated;
    uint public penaltyCompensation;
    bool public isRenewed;

    uint public signDate;
    uint public penaltyAmount;
    string public penaltyDetails;

    event StateTransition(State from, State to);
    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event early_termination();
    event allocate_priority_capacity();
    event approve_alternative_supplier();
    event conduct_audit();
    event product_quality_violation();
    event update_insurance_status();
    event late_product_supply();

    constructor(address _walletA, address _walletB) {
        partyA = Party("SutroVax", _walletA, false);
        partyB = Party("Sutro", _walletB, false);
        contractEffectiveDate = 1527552000; // 2018-05-29
        contractEndDate = 1627689600; // 2021-07-31
        terminationNoticePeriod = 60 days;
        alternativeSupplierApproved = false;
        priorityAllocation = false;
        minimumCapacity = 10000;
        productQualityStatus = true;
        violationDetails = "";
        isTerminated = false;
        penaltyCompensation = 0;
        currentState = State.draft;
    }

    modifier onlyInState(State _state) {
        require(currentState == _state, "Invalid state operation.");
        _;
    }

    function signAgreement() public onlyInState(State.draft) {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed && block.timestamp >= contractEffectiveDate && block.timestamp <= contractEndDate) {
            signDate = block.timestamp;
            currentState = State.active;
            emit sign_agreement();
            emit StateTransition(State.draft, State.active);
        }
    }

    function contractRenewalCheck(uint renewPeriod) public onlyInState(State.active) {
        require(!isTerminated, "Contract already terminated.");
        require(block.timestamp > contractEndDate, "Contract period not ended.");
        isRenewed = true;
        contractEndDate += renewPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public onlyInState(State.active) {
        require(block.timestamp < contractEndDate - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function earlyTermination() public onlyInState(State.active) {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp < contractEndDate, "Cannot terminate after contract end date.");
        require(terminationNoticeDate > 0, "No termination notice provided.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit early_termination();
        emit StateTransition(State.active, State.terminated);
    }

    function allocatePriorityCapacity(uint capacity) public onlyInState(State.active) {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(capacity > minimumCapacity, "Capacity too low.");
        require(!priorityAllocation, "Priority already allocated.");
        priorityAllocation = true;
        emit allocate_priority_capacity();
    }

    function approveAlternativeSupplier() public onlyInState(State.active) {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        alternativeSupplierApproved = true;
        emit approve_alternative_supplier();
    }

    function conductAudit(uint _auditStatus) public onlyInState(State.active) {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        auditStatus = _auditStatus;
        emit conduct_audit();
    }

    function reportProductQualityViolation() public onlyInState(State.active) {
        require(!productQualityStatus, "Product quality status is satisfactory.");
        violationDetails = "Product quality does not meet agreement";
        currentState = State.violated;
        emit product_quality_violation();
        emit StateTransition(State.active, State.violated);
    }

    function updateInsuranceStatus(bool[2] memory newInsuranceStatus) public onlyInState(State.active) {
        if (msg.sender == partyA.wallet) {
            insuranceStatus[0] = newInsuranceStatus[0];
        } else if (msg.sender == partyB.wallet) {
            insuranceStatus[1] = newInsuranceStatus[1];
        }
        emit update_insurance_status();
    }

    function recordLateProductSupply(uint _penaltyAmount, string memory _penaltyDetails, uint agreedDeliveryDate) public onlyInState(State.active) {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp > agreedDeliveryDate, "Not late.");
        penaltyCompensation = _penaltyAmount;
        penaltyDetails = _penaltyDetails;
        emit late_product_supply();
    }

    function compensateForLateSupply() public onlyInState(State.active) {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(penaltyCompensation > 0, "No penalty to compensate.");
        (bool success, ) = partyA.wallet.call{value: penaltyCompensation}("");
        require(success, "Transfer failed.");
        penaltyCompensation = 0;
        emit late_product_supply();
    }

    // Additional functions for contract functionality can be added here
}
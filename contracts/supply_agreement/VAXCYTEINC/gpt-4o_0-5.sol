// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public contractEffectiveDate;
    uint256 public contractEndDate;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public alternativeSupplierApproved;
    bool public priorityAllocation;
    uint256 public minimumCapacity;
    bool public productQualityStatus;
    bool public isTerminated;
    uint256 public penaltyCompensation;
    bool[] public insuranceStatus;
    string public violationDetails;
    uint256 public compensationAmount;
    uint256 public penaltyDate;

    event SignAgreement();
    event ContractRenewalCheck();
    event NotifyTermination();
    event EarlyTermination();
    event AllocatePriorityCapacity();
    event ApproveAlternativeSupplier();
    event ConductAudit();
    event ProductQualityViolation();
    event UpdateInsuranceStatus();
    event LateProductSupply();
    event StateTransition(State from, State to);

    constructor(address partyAAddress, address partyBAddress) {
        partyA = Party("SutroVax", partyAAddress, false);
        partyB = Party("Sutro", partyBAddress, false);
        contractEffectiveDate = 1527552000; // 2018-05-29
        contractEndDate = 1627689600; // 2021-07-31
        terminationNoticePeriod = 60 days;
        alternativeSupplierApproved = false;
        priorityAllocation = false;
        minimumCapacity = 10000;
        productQualityStatus = true;
        insuranceStatus = [true, true];
        isTerminated = false;
        penaltyCompensation = 0;
        currentState = State.Draft;
    }

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed && block.timestamp >= contractEffectiveDate && block.timestamp <= contractEndDate) {
            currentState = State.Active;
            emit SignAgreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck(uint256 renewPeriod) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > contractEndDate && !isTerminated, "Cannot renew contract.");
        contractEndDate += renewPeriod;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= contractEndDate - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function earlyTermination() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp < contractEndDate && terminationNoticeDate != 0, "Cannot terminate early.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit EarlyTermination();
        emit StateTransition(State.Active, State.Terminated);
    }

    function allocatePriorityCapacity(uint256 capacity) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(capacity > minimumCapacity && !priorityAllocation, "Cannot allocate priority capacity.");
        priorityAllocation = true;
        emit AllocatePriorityCapacity();
    }

    function approveAlternativeSupplier() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        alternativeSupplierApproved = true;
        emit ApproveAlternativeSupplier();
    }

    function conductAudit(bool auditStatus) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        productQualityStatus = auditStatus;
        emit ConductAudit();
    }

    function productQualityViolation() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(!productQualityStatus, "Product quality meets agreement.");
        violationDetails = "Product quality does not meet agreement";
        currentState = State.Violated;
        emit ProductQualityViolation();
        emit StateTransition(State.Active, State.Violated);
    }

    function updateInsuranceStatus(bool[] memory newInsuranceStatus) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            insuranceStatus[0] = newInsuranceStatus[0];
        } else if (msg.sender == partyB.wallet) {
            insuranceStatus[1] = newInsuranceStatus[1];
        }
        emit UpdateInsuranceStatus();
    }

    function lateProductSupply(uint256 penaltyAmount, string memory penaltyDetails, uint256 agreedDeliveryDate) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp > agreedDeliveryDate, "Product supply is not late.");
        compensationAmount = penaltyAmount;
        violationDetails = penaltyDetails;
        penaltyDate = block.timestamp;
        emit LateProductSupply();
    }

    function lateProductSupplyPayment() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(compensationAmount > 0, "No compensation due.");
        payable(partyA.wallet).transfer(compensationAmount);
        compensationAmount = 0;
        emit LateProductSupply();
    }
}
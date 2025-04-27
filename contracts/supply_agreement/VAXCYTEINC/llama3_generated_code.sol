pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated }
    State public currentState;

    address public partyA;
    address public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint public contractEffectiveDate;
    uint public contractEndDate;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public alternativeSupplierApproved;
    bool public priorityAllocation;
    uint public minimumCapacity;
    bool public productQualityStatus;
    string public auditStatus;
    bool[2] public insuranceStatus;
    string public violationDetails;
    bool public isTerminated;
    uint public penaltyCompensation;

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
    event StateTransition(State, State);

    constructor() {
        partyAName = "SutroVax";
        partyBName = "Sutro";
        partyASigned = false;
        partyBSigned = false;
        contractEffectiveDate = 1527571200; // 2018-05-29
        contractEndDate = 1625145600; // 2021-07-31
        terminationNoticePeriod = 60 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        alternativeSupplierApproved = false;
        priorityAllocation = false;
        minimumCapacity = 10000;
        productQualityStatus = true;
        auditStatus = "";
        insuranceStatus = [true, true];
        violationDetails = "";
        isTerminated = false;
        penaltyCompensation = 0;
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned && block.timestamp >= contractEffectiveDate && block.timestamp <= contractEndDate) {
            signDate = block.timestamp;
        }
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
        currentState = State.active;
    }

    function contractRenewalCheck(uint renewPeriod) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > contractEndDate && !isTerminated, "Invalid renewal period.");
        isRenewed = true;
        contractEndDate += renewPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < contractEndDate - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function earlyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp < contractEndDate && terminationNoticeDate != 0, "Invalid termination.");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit early_termination();
        emit StateTransition(State.active, State.terminated);
        currentState = State.terminated;
    }

    function allocatePriorityCapacity(uint capacity) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(capacity > minimumCapacity && !priorityAllocation, "Invalid capacity allocation.");
        priorityAllocation = true;
        emit allocate_priority_capacity();
    }

    function approveAlternativeSupplier() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        alternativeSupplierApproved = true;
        emit approve_alternative_supplier();
    }

    function conductAudit(string memory auditStatus_) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        auditStatus = auditStatus_;
        emit conduct_audit();
    }

    function productQualityViolation() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!productQualityStatus, "Product quality is valid.");
        violationDetails = "Product quality does not meet agreement";
        emit product_quality_violation();
        emit StateTransition(State.active, State.violated);
        currentState = State.violated;
    }

    function updateInsuranceStatus(bool[2] memory newInsuranceStatus) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        insuranceStatus = newInsuranceStatus;
        emit update_insurance_status();
    }

    function lateProductSupply(uint penaltyAmount, string memory penaltyDetails, uint agreedDeliveryDate) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > agreedDeliveryDate, "Delivery date not passed.");
        penaltyCompensation = penaltyAmount;
        emit late_product_supply();
        emit notify(partyB, "Compensation updated");
    }

    function lateProductSupply() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(penaltyCompensation != 0, "No compensation due.");
        safeTransfer(payable(partyA), penaltyCompensation);
        penaltyCompensation = 0;
        emit late_product_supply();
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

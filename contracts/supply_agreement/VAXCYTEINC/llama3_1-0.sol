pragma solidity ^0.8.0;

contract Agreement {
    // State enumeration
    enum State { draft, active, terminated, violated }

    // State variables
    State public currentState;
    address public partyAwallet;
    address public partyBwallet;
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

    // Events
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
    event compensation_update(address party);
    event StateTransition(State from, State to);

    // Constructor
    constructor() {
        partyAwallet = payable(address("SutroVax"));
        partyBwallet = payable(address("Sutro"));
        contractEffectiveDate = block.timestamp; // assuming contract effective date is current timestamp
        contractEndDate = block.timestamp + 3 years; // assuming contract end date is 3 years from now
        terminationNoticePeriod = 60 days;
        partyASigned = false;
        partyBSigned = false;
        currentState = State.draft;
    }

    // Transition functions
    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyAwallet || msg.sender == partyBwallet, "Unauthorized party.");
        if (msg.sender == partyAwallet) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            signDate = block.timestamp;
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck(uint renewPeriod) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyAwallet || msg.sender == partyBwallet, "Unauthorized party.");
        require(block.timestamp > contractEndDate, "Contract end date not reached.");
        require(!isTerminated, "Contract is terminated.");
        isRenewed = true;
        contractEndDate += renewPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyAwallet || msg.sender == partyBwallet, "Unauthorized party.");
        require(block.timestamp < contractEndDate - terminationNoticePeriod, "Termination notice period not met.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function earlyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyAwallet, "Unauthorized party.");
        require(block.timestamp < contractEndDate, "Contract end date reached.");
        require(terminationNoticeDate != 0, "Termination notice date not set.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit early_termination();
        emit StateTransition(State.active, State.terminated);
    }

    function allocatePriorityCapacity(uint capacity) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyBwallet, "Unauthorized party.");
        require(capacity > minimumCapacity, "Capacity is below minimum.");
        require(!priorityAllocation, "Priority allocation already set.");
        priorityAllocation = true;
        emit allocate_priority_capacity();
    }

    function approveAlternativeSupplier() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyBwallet, "Unauthorized party.");
        alternativeSupplierApproved = true;
        emit approve_alternative_supplier();
    }

    function conductAudit(string memory newAuditStatus) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyAwallet, "Unauthorized party.");
        auditStatus = newAuditStatus;
        emit conduct_audit();
    }

    function productQualityViolation() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyAwallet || msg.sender == partyBwallet, "Unauthorized party.");
        require(!productQualityStatus, "Product quality meets agreement.");
        violationDetails = "Product quality does not meet agreement";
        currentState = State.violated;
        emit product_quality_violation();
        emit StateTransition(State.active, State.violated);
    }

    function updateInsuranceStatus(bool[2] memory newInsuranceStatus) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyAwallet || msg.sender == partyBwallet, "Unauthorized party.");
        insuranceStatus = newInsuranceStatus;
        emit update_insurance_status();
    }

    function lateProductSupply(uint penaltyAmount, string memory penaltyDetails, uint agreedDeliveryDate) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyAwallet, "Unauthorized party.");
        require(block.timestamp > agreedDeliveryDate, "Agreed delivery date not reached.");
        penaltyCompensation = penaltyAmount;
        emit late_product_supply();
        emit compensation_update(partyBwallet);
    }

    function lateProductSupplyCompensation() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyBwallet, "Unauthorized party.");
        require(penaltyCompensation != 0, "No compensation due.");
        safeTransfer(payable(partyAwallet), penaltyCompensation);
        penaltyCompensation = 0;
        emit late_product_supply();
    }

    // Helper function for safe transfer
    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }
}

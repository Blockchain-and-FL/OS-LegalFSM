pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated }
    State public currentState;

    address public partyA;
    address public partyB;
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
    bool[] public insuranceStatus;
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
        partyA = payable(address(uint160(uint256(keccak256(abi.encodePacked("SutroVax"))))));
        partyB = payable(address(uint160(uint256(keccak256(abi.encodePacked("Sutro"))))));
        contractEffectiveDate = uint256(uint160(uint256(keccak256(abi.encodePacked("2018-05-29")))));
        contractEndDate = uint256(uint160(uint256(keccak256(abi.encodePacked("2021-07-31")))));
        terminationNoticePeriod = 60 days;
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        require(partyASigned && partyBSigned, "Both parties must sign the agreement.");
        require(block.timestamp >= contractEffectiveDate && block.timestamp <= contractEndDate, "Contract effective period not met.");
        uint signDate = block.timestamp;
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck(uint renewPeriod) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > contractEndDate && !isTerminated, "Contract renewal not possible.");
        isRenewed = true;
        contractEndDate += renewPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < contractEndDate - terminationNoticePeriod, "Termination notice period not met.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function earlyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp < contractEndDate && terminationNoticeDate != 0, "Early termination not possible.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit early_termination();
        emit StateTransition(State.active, State.terminated);
    }

    function allocatePriorityCapacity(uint capacity) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(capacity > minimumCapacity && !priorityAllocation, "Priority allocation not possible.");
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
        require(!productQualityStatus, "Product quality status is true.");
        violationDetails = "Product quality does not meet agreement";
        currentState = State.violated;
        emit product_quality_violation();
        emit StateTransition(State.active, State.violated);
    }

    function updateInsuranceStatus(bool[] memory newInsuranceStatus) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        insuranceStatus = newInsuranceStatus;
        emit update_insurance_status();
    }

    function lateProductSupply(uint penaltyAmount, string memory penaltyDetails, uint agreedDeliveryDate) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > agreedDeliveryDate, "Late product supply not possible.");
        penaltyCompensation = penaltyAmount;
        emit late_product_supply();
    }

    function lateProductSupply() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(penaltyCompensation != 0, "No compensation to transfer.");
        safeTransfer(payable(partyA), penaltyCompensation);
        penaltyCompensation = 0;
        emit late_product_supply();
    }
}

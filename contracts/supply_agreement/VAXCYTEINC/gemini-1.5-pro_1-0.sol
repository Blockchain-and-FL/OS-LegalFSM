pragma solidity ^0.8.0;

enum State { draft, active, terminated, violated }

contract SupplyChainContract {

    address public partyA;
    address public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint256 public contractEffectiveDate;
    uint256 public contractEndDate;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public alternativeSupplierApproved;
    bool public priorityAllocation;
    uint256 public minimumCapacity;
    bool public productQualityStatus;
    string public auditStatus;
    bool[2] public insuranceStatus;
    string public violationDetails;
    bool public isTerminated;
    uint256 public penaltyCompensation;
    uint256 public signDate;
    bool public isRenewed;
    uint compensationAmount;


    State public currentState;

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
    event late_product_supply(uint256 amount, string details);
    event make_payment();

    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        partyAName = "SutroVax";
        partyBName = "Sutro";
        contractEffectiveDate = 1527609600; // "2018-05-29"
        contractEndDate = 1627689600; // "2021-07-31"
        terminationNoticePeriod = 60 * 24 * 3600; // 60 days in seconds
        minimumCapacity = 10000;
        productQualityStatus = true;
        insuranceStatus = [true, true];
        currentState = State.draft;
    }


    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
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
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function contractRenewalCheck(uint256 renewPeriod) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > contractEndDate && !isTerminated, "Renewal conditions not met.");

        isRenewed = true;
        contractEndDate = contractEndDate + renewPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= contractEndDate - terminationNoticePeriod, "Invalid termination notice time.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function earlyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp < contractEndDate && terminationNoticeDate > 0, "Early termination conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit early_termination();
        emit StateTransition(State.active, State.terminated);

    }

    function allocatePriorityCapacity(uint256 capacity) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(capacity > minimumCapacity && !priorityAllocation, "Priority allocation conditions not met.");

        priorityAllocation = true;
        emit allocate_priority_capacity();
    }

    function approveAlternativeSupplier() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");

        alternativeSupplierApproved = true;
        emit approve_alternative_supplier();
    }

    function conductAudit(string memory auditStatusInput) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");

        auditStatus = auditStatusInput;
        emit conduct_audit();
    }

    function productQualityViolation() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!productQualityStatus, "Product quality meets agreement.");

        violationDetails = "Product quality does not meet agreement";
        currentState = State.violated;
        emit product_quality_violation();
        emit StateTransition(State.active, State.violated);
    }

    function updateInsuranceStatus(bool[2] memory newInsuranceStatus) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");

        insuranceStatus = newInsuranceStatus;
        emit update_insurance_status();
    }


    function lateProductSupplyPartyA(uint256 penaltyAmount, string memory penaltyDetails, uint256 agreedDeliveryDate) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > agreedDeliveryDate, "Delivery is not late.");

        compensationAmount = penaltyAmount;
          emit late_product_supply(penaltyAmount, penaltyDetails);
    }

    function lateProductSupplyPartyB() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(compensationAmount != 0, "No compensation amount set.");

        safeTransfer(payable(partyA), compensationAmount);
        compensationAmount = 0;
         emit late_product_supply(compensationAmount,"paid");
    }
}
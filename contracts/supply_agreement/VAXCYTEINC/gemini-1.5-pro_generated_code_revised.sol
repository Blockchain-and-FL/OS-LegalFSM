pragma solidity ^0.8.0;

contract SupplyChainContract {

    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }
    Party public partyA;
    Party public partyB;

    uint256 public contractEffectiveDate;
    uint256 public contractEndDate;
    uint256 public terminationNoticePeriod = 60 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;

    bool public alternativeSupplierApproved;
    bool public priorityAllocation;
    uint256 public minimumCapacity = 10000;
    bool public productQualityStatus = true;
    string public auditStatus;
    bool[2] public insuranceStatus=[true,true];
    string public violationDetails;
    bool public isTerminated;
    uint256 public penaltyCompensation;
    uint256 public signDate;
    bool public isRenewed;

    uint256 constant DAY_IN_SECONDS = 1 days; // Use a constant for better readability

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


    constructor(address payable _partyA, address payable _partyB) {
        partyA.name = "SutroVax";
        partyB.name = "Sutro";
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;

        contractEffectiveDate = 1527571200; // 2018-05-29
        contractEndDate = 1627728000; // 2021-07-31

        currentState = State.draft;
    }



    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed && block.timestamp >= contractEffectiveDate && block.timestamp <= contractEndDate) {
            signDate = block.timestamp;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }

        emit sign_agreement();
    }

    function contractRenewalCheck(uint256 renewPeriod) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > contractEndDate && !isTerminated, "Renewal conditions not met.");

        isRenewed = true;
        contractEndDate = contractEndDate + renewPeriod;

        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < contractEndDate - terminationNoticePeriod, "Too late for termination notice.");


        terminationNoticeDate = block.timestamp;


        emit notify_termination();
    }

    function earlyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp < contractEndDate && terminationNoticeDate != 0, "Termination conditions not met");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit early_termination();
        emit StateTransition(State.active, State.terminated);
    }

    function allocatePriorityCapacity(uint256 capacity) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(capacity > minimumCapacity && !priorityAllocation, "Allocation conditions not met.");

        priorityAllocation = true;

        emit allocate_priority_capacity();
    }

    function approveAlternativeSupplier() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        alternativeSupplierApproved = true;

        emit approve_alternative_supplier();
    }

    function conductAudit(string memory auditStatusInput) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");

        auditStatus = auditStatusInput;

        emit conduct_audit();
    }

    function productQualityViolation() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(!productQualityStatus, "Product quality meets agreement.");

        violationDetails = "Product quality does not meet agreement";
        currentState = State.violated;
        emit product_quality_violation();
        emit StateTransition(State.active, State.violated);
    }


    function updateInsuranceStatus(bool[2] memory newInsuranceStatus) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        insuranceStatus = newInsuranceStatus;

        emit update_insurance_status();

    }


    function lateProductSupply(uint256 penaltyAmount, string memory penaltyDetails, uint256 agreedDeliveryDate) public {
          require(currentState == State.active, "Invalid state transition.");
          require(msg.sender == partyA.wallet, "Unauthorized party.");
          require(block.timestamp > agreedDeliveryDate, "Delivery is not late.");

          penaltyCompensation = penaltyAmount;


          emit late_product_supply(penaltyAmount, penaltyDetails);
      }

      function claimCompensation() public {
          require(currentState == State.active, "Invalid state transition.");
          require(msg.sender == partyB.wallet, "Unauthorized party.");
          require(penaltyCompensation != 0, "No compensation to claim.");


          (bool success, ) = partyA.wallet.call{value: penaltyCompensation}(""); // Use call to handle potential failures
          if(success) {
            penaltyCompensation = 0;
          }

          // Note: Handle potential failure of the transfer.

           emit late_product_supply(penaltyCompensation, ""); // Emitting the event to Indicate claiming status. Details can be omitted or "claimed" can be added
      }


       function safeTransfer(address payable _to, uint256 _amount) internal {  // Internal function to handle transfers safely
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}
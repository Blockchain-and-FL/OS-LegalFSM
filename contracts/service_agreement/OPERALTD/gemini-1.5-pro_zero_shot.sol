pragma solidity ^0.8.0;

contract ServiceAgreement {

    struct Party {
        string name;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    uint256 public signDate;
    string public RBI; // Changed to string to store name if needed.  Consider using address if RBI acts as an on-chain entity.
    uint256 public serviceStart;
    uint256 public serviceEnd;
    uint256 public constant effectivePeriod = 365 days; // Using constant for immutability.
    bool public isTerminated;
    uint256 public constant terminationNoticePeriod = 30 days; // Using constant for immutability.
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isRenewed;
    bool public dataProtectionComplied;
    string[] public violations;
    uint256 public totalLiability;
    uint256 public constant maxLiability = 10000; // Using constant for immutability.
    bool public rbiAuditStatus;
    


    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    event StateChanged(State newState);
    event AgreementSigned(address indexed party);
    event TerminationNotified(address indexed party);
    event RBIAuditRequested();
    event DataLossDetected();
    event LiabilityClaim(uint256 amount);
    event IPInfringementDetected();



    constructor() {
        partyA.name = "PC Financial Services Private Limited";
        partyB.name = "Mobimagic Co., Ltd.";
        serviceStart = block.timestamp; // Initialize with contract deployment time.  Consider setting this explicitly.
        serviceEnd = serviceStart + effectivePeriod;
        dataProtectionComplied = true;
        currentState = State.Draft;
    }


    modifier onlyParty() {
         require(msg.sender == address(this), "Only parties can call this function."); // Placeholder, implement address resolution for partyA and partyB
        _;
    }

      // Placeholder, implement address resolution for RBI.
    modifier onlyRBI() {
        require(msg.sender == address(this), "Only RBI can call this function."); 
        _;
    }

    function signAgreement() external onlyParty {
        require(currentState == State.Draft, "Agreement can only be signed in Draft state.");

        if (msg.sender == address(this) /* replace with address resolution for partyA */) { 
            partyA.signed = true;

        } else if (msg.sender == address(this) /* replace with address resolution for partyB */ ) {
            partyB.signed = true;
        }
        emit AgreementSigned(msg.sender);

        if (partyA.signed && partyB.signed) {
            signDate = block.timestamp;
            currentState = State.Active;
            emit StateChanged(State.Active);
        }
    }


    function contractRenewalCheck() external {
        require(currentState == State.Active, "Contract can only be renewed in Active state.");
        require(block.timestamp > serviceEnd && !isTerminated, "Renewal conditions not met.");

        isRenewed = true;
        serviceEnd = serviceEnd + effectivePeriod;
    }

    function notifyTermination() external onlyParty {
        require(currentState == State.Active, "Termination can only be notified in Active state.");
        require(block.timestamp < serviceEnd - terminationNoticePeriod, "Termination notice period has passed."); // Guard condition

        terminationNoticeDate = block.timestamp;
        emit TerminationNotified(msg.sender);
    }



    function terminateAgreement() external onlyParty{
        require(currentState == State.Active, "Agreement can only be terminated in Active state.");
        require(block.timestamp < serviceEnd && terminationNoticeDate != 0, "Termination conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateChanged(State.Terminated);
    }

    function dataProtectionCheck() external onlyParty {
        require(currentState == State.Active, "Data protection check can only occur in Active state.");
        require(!dataProtectionComplied, "Data protection is already complied with.");

        violations.push("Data protection non-compliance");       
        currentState = State.Violated;
         emit StateChanged(State.Violated);
    }

    function requestRBIAudit() external onlyRBI {
        require(currentState == State.Active, "RBI audit can only be requested in Active state.");

        rbiAuditStatus = true;
        emit RBIAuditRequested();
    }

    function dataLossDetected() external /* onlyPartyB */ { // Adjust modifier if needed.
        require(currentState == State.Active, "Data loss can only be detected in Active state.");
        // Assuming dataLoss is provided off-chain and the event is triggered when confirmed
        

        violations.push("Data retention issue");
        currentState = State.Violated;
        emit StateChanged(State.Violated);
        emit DataLossDetected();
    }


    function liabilityClaim(uint256 amount) external onlyParty {
        require(currentState == State.Active, "Liability claim can only be made in Active state.");
        require(amount > maxLiability, "Liability amount does not exceed maximum.");

        violations.push("accumulated loss more than maximum liability");
        currentState = State.Violated;
        emit StateChanged(State.Violated);
        emit LiabilityClaim(amount); // Emit the amount claimed
    }


    function ipInfringementDetected() external onlyParty {
        require(currentState == State.Active, "IP infringement can only be detected in Active state.");

        violations.push("IP infringement");
        if (block.timestamp > serviceEnd) {
            isTerminated = true;
        }
        currentState = State.Violated;
        emit StateChanged(State.Violated);
        emit IPInfringementDetected();
    }
}

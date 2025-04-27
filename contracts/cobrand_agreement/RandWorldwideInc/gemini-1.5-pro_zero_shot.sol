pragma solidity ^0.8.0;

contract Agreement {

    struct Party {
        string name;
        bool signed;
        uint256 revenueShare; // Added for revenue distribution
    }

    Party public partyA;
    Party public partyB;
    uint256 public executionDate;
    uint256 public effectivePeriod;
    uint256 public endDate;
    bool public isRenewed;
    uint256 public renewPeriod;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    string public hostingParty;
    uint256 public lastAuditDate;


    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    constructor() {
        partyA.name = "Dassault Systemes";
        partyB.name = "PlanetCAD";
        executionDate = 1005187200; // "2000-11-14" as a Unix timestamp. Solidity doesn't have native date/time types 
        effectivePeriod = 3 * 365 days;
        renewPeriod = 12 * 30 days;
        terminationNoticePeriod = 180 days;
        hostingParty = partyA.name;
        currentState = State.Draft;
    }

    event AgreementSigned(address indexed party);
    event TerminationNotified(address indexed party);
    event AgreementTerminated();
    event ContractRenewed();
    event RevenueDistribution(address indexed by, uint256 amountA, uint256 amountB);
    event MarkUsageDisapproved(address indexed by);
    event AuditAuthorized(address indexed by);

    modifier onlyParty() {
        require(msg.sender == address(this), "Only parties can call this function."); // Placeholder for party identification.  A real implementation  would need a mechanism for parties to interact with the contract
        _;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Agreement is not in draft state.");

        string memory currentActor; 
        // Placeholder for actor identification. A real implementation would need a mechanism to identify the calling party.
        if (msg.sender == address(this)) { // Placeholder
            currentActor = partyA.name; // Placeholder
        } else { // Placeholder
            currentActor = partyB.name; // Placeholder
        }

        if (keccak256(bytes(currentActor)) == keccak256(bytes(partyA.name))) {
            partyA.signed = true;
        } else if (keccak256(bytes(currentActor)) == keccak256(bytes(partyB.name))) {
            partyB.signed = true;
        }
        

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
        }

        emit AgreementSigned(msg.sender);

    }


    function notifyTermination() public onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Termination notice period has passed.");

       terminationNoticeDate = block.timestamp;
       emit TerminationNotified(msg.sender);

    }

    function terminateAgreement() public onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp < endDate, "Agreement has already expired.");
        require(terminationNoticeDate != 0, "Termination notice has not been sent.");


        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;


        emit AgreementTerminated();

    }

    function contractRenewed() public onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp >= endDate && !isTerminated, "Agreement is not eligible for renewal.");

        executionDate = block.timestamp;
        isRenewed = true;

        // Update endDate (not explicitly in FSM, but logically needed).
        endDate = executionDate + effectivePeriod;
        emit ContractRenewed();

    }



    function revenueDistribution(uint256 revenueShareForA, uint256 revenueShareForB, uint256 revenue) public onlyParty {       
         require(currentState == State.Active, "Agreement is not active.");

        string memory currentActor; 
        if (msg.sender == address(this)) { // Placeholder
            currentActor = partyA.name; // Placeholder
        }  else { // Placeholder
            currentActor = partyB.name;// Placeholder
        }
        require((keccak256(bytes(hostingParty)) == keccak256(bytes("PlanetCAD")) || keccak256(bytes(hostingParty)) == keccak256(bytes("Dassault Systemes"))) && keccak256(bytes(currentActor)) == keccak256(bytes(hostingParty)), "Invalid hosting party or caller.");

        partyA.revenueShare = revenueShareForA;
        partyB.revenueShare = revenueShareForB;


        // Placeholder for transfer logic.  A real implementation would send the actual amounts.
        uint256 amountA = partyA.revenueShare * revenue;
        uint256 amountB = partyB.revenueShare * revenue;


        emit RevenueDistribution(msg.sender, amountA, amountB);
    }


    function approveMarkUsage(string memory purpose) public onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(!isTerminated, "Agreement is terminated.");


        bytes32 purposeHash = keccak256(bytes(purpose));
        if (purposeHash != keccak256(bytes("Advertising")) && purposeHash != keccak256(bytes("Marketing")) && purposeHash != keccak256(bytes("Promotion")) && purposeHash != keccak256(bytes("Sale"))) {

            currentState = State.Violated;

             emit MarkUsageDisapproved(msg.sender); 
        }



    }


    function auditRequest(bool auditRequest) public onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(auditRequest && (lastAuditDate == 0 || block.timestamp > lastAuditDate + 365 days));
    
        lastAuditDate = block.timestamp;
        emit AuditAuthorized(msg.sender);


    }
}
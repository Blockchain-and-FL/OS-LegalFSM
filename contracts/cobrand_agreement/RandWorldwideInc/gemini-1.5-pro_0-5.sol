pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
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
    uint256 public revenueShareForA;
    uint256 public revenueShareForB;


    event StateTransition(State from, State to);
    event sign_agreement();
    event notify_termination();
    event terminate_agreement();
    event contract_renewed();
    event revenue_distribution();
    event approve_mark_usage();
    event audit_request();
    event make_payment();



    constructor() {
        partyA.name = "Dassault Systemes";
        partyB.name = "PlanetCAD";
        executionDate = 1005196800; //"2000-11-14"
        effectivePeriod = 3 * 365 days;
        renewPeriod = 12 * 30 days;
        terminationNoticePeriod = 180 days;
        hostingParty = partyA.name;
        currentState = State.draft;
    }


    function setPartyAWallet(address payable _wallet) public {
        require(msg.sender == address(this), "Only contract can set wallets"); // Enhanced security
        partyA.wallet = _wallet;
    }

    function setPartyBWallet(address payable _wallet) public {
        require(msg.sender == address(this), "Only contract can set wallets"); // Enhanced security
        partyB.wallet = _wallet;
    }

    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late for termination notice.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not given.");
        require(block.timestamp < endDate, "Agreement already expired.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function contractRenewed() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= endDate && !isTerminated, "Renewal conditions not met.");

        executionDate = block.timestamp;
        isRenewed = true;
        endDate = executionDate + effectivePeriod; // Reset endDate after renewal
        emit contract_renewed();
    }

    function revenueDistribution(string memory _hostingParty, uint256 _revenueShareForA, uint256 _revenueShareForB, uint256 _revenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(keccak256(bytes(_hostingParty)) == keccak256(bytes(partyA.name)) || keccak256(bytes(_hostingParty)) == keccak256(bytes(partyB.name)), "Invalid hosting party.");
        require(msg.sender == (keccak256(bytes(_hostingParty)) == keccak256(bytes(partyA.name)) ? partyA.wallet : partyB.wallet), "Unauthorized party.");


        revenueShareForA = _revenueShareForA;
        revenueShareForB = _revenueShareForB;
        safeTransfer(partyA.wallet, revenueShareForA * _revenue);
        safeTransfer(partyB.wallet, revenueShareForB * _revenue);
        emit revenue_distribution();
    }


    function approveMarkUsage(string memory _purpose) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(!isTerminated, "Agreement is terminated.");

        bytes32 purposeHash = keccak256(bytes(_purpose));
        require(!(purposeHash == keccak256(bytes("Advertising")) || purposeHash == keccak256(bytes("Marketing")) || purposeHash == keccak256(bytes("Promotion")) || purposeHash == keccak256(bytes("Sale"))), "Invalid purpose.");

        // Placeholder for disapproval action
        currentState = State.violated;
        emit approve_mark_usage();
        emit StateTransition(State.active, State.violated);
    }

    function auditRequest(bool _auditRequest) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(_auditRequest , "Audit request is false.");
        require(lastAuditDate == 0 || block.timestamp > lastAuditDate + 365 days, "Too soon for another audit.");

        // Placeholder for authorization action
        lastAuditDate = block.timestamp;
        emit audit_request();
    }
}
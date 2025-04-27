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
        executionDate = block.timestamp; // Placeholder - should be set to the actual date "2000-11-14" in a real-world scenario
        effectivePeriod = 3 * 365 days;
        renewPeriod = 12 * 30 days;
        terminationNoticePeriod = 180 days;
        hostingParty = partyA.name; 
        currentState = State.draft;
    }

    function setWalletAddresses(address payable _partyAAddress, address payable _partyBAddress) public {
        require(currentState == State.draft, "Can only set addresses in draft state");
        partyA.wallet = _partyAAddress;
        partyB.wallet = _partyBAddress;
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
        require(block.timestamp < endDate, "Beyond contract period.");
        require(terminationNoticeDate != 0, "Termination not notified.");


        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
       
    }

    function contractRenewed() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= endDate && !isTerminated, "Invalid renewal conditions.");

        executionDate = block.timestamp;
        isRenewed = true;
        endDate = executionDate + effectivePeriod; // Reset the end date
        emit contract_renewed();
    }


    function revenueDistribution(string memory _hostingParty, uint256 _revenueShareForA, uint256 _revenueShareForB, uint256 _revenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require((keccak256(abi.encodePacked(_hostingParty)) == keccak256(abi.encodePacked("PlanetCAD"))) || (keccak256(abi.encodePacked(_hostingParty)) == keccak256(abi.encodePacked("Dassault Systemes"))), "Invalid hosting party.");
        require(msg.sender == (keccak256(abi.encodePacked(_hostingParty)) == keccak256(abi.encodePacked(partyA.name)) ? partyA.wallet : partyB.wallet) , "Unauthorized party."); // Adjusted for string comparison


        revenueShareForA = _revenueShareForA;
        revenueShareForB = _revenueShareForB;

        safeTransfer(partyA.wallet, _revenue * _revenueShareForA / 100); // Assuming revenue share is a percentage
        safeTransfer(partyB.wallet, _revenue * _revenueShareForB / 100); 

        emit revenue_distribution();
    }

    function approveMarkUsage(string memory _purpose) public {
           require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(!isTerminated, "Contract is terminated.");

 bytes32 purposeHash = keccak256(abi.encodePacked(_purpose));
        require(
            purposeHash != keccak256(abi.encodePacked("Advertising")) &&
            purposeHash != keccak256(abi.encodePacked("Marketing")) &&
            purposeHash != keccak256(abi.encodePacked("Promotion")) &&
            purposeHash != keccak256(abi.encodePacked("Sale")),
            "Disapproved mark usage."
        );

        currentState = State.violated; // Transition to violated state
        emit approve_mark_usage();
        emit StateTransition(State.active, State.violated);
    }


    function auditRequest(bool _auditRequest) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(_auditRequest , "Audit Request is not provided.");
        require(lastAuditDate == 0 || block.timestamp > lastAuditDate + 365 days, "Too soon for another audit.");
        // authorize audit -  This action is unclear. Assuming it's just recording the audit date. If there's a specific audit authorization mechanism, it should be added here.

        lastAuditDate = block.timestamp;

        emit audit_request();
    }

        function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}
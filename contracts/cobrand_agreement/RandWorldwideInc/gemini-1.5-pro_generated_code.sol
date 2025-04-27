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

    uint public executionDate;
    uint public effectivePeriod;
    uint public endDate;
    bool public isRenewed;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    string public hostingParty;
    uint public lastAuditDate;


    uint public revenueShareForA;
    uint public revenueShareForB;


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
        executionDate = 1005129600; //"2000-11-14" timestamp
        effectivePeriod = 3 * 365 days;
        renewPeriod = 12 * 30 days;
        terminationNoticePeriod = 180 days;
        hostingParty = partyA.name;
        currentState = State.draft;
    }


    function setWalletAddresses(address payable _partyAAddress, address payable _partyBAddress) public {
                require(currentState == State.draft, "Wallets can be set in draft state only.");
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
        require(terminationNoticeDate != 0, "Termination notice not given.");
        require(block.timestamp < endDate , "Agreement period over");


        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function contractRenewed() public {
        require(currentState == State.active, "Invalid state transition.");
         require(block.timestamp > endDate && !isTerminated, "Invalid renewal conditions");


        executionDate = block.timestamp;
        isRenewed = true;
        endDate = executionDate + effectivePeriod; // Reset end date
        emit contract_renewed();
    }

    function revenueDistribution(string memory _hostingParty, uint _revenueShareForA, uint _revenueShareForB, uint _revenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require((keccak256(abi.encodePacked(_hostingParty)) == keccak256(abi.encodePacked("PlanetCAD"))) || (keccak256(abi.encodePacked(_hostingParty)) == keccak256(abi.encodePacked("Dassault Systemes"))), "Invalid hosting party.");
        require(msg.sender == (keccak256(abi.encodePacked(_hostingParty)) == keccak256(abi.encodePacked(partyA.name)) ? partyA.wallet : partyB.wallet), "Unauthorized party.");


        revenueShareForA = _revenueShareForA;
        revenueShareForB = _revenueShareForB;

        safeTransfer(partyA.wallet, (revenueShareForA * _revenue) / 100);
        safeTransfer(partyB.wallet, (revenueShareForB * _revenue) / 100);

        emit revenue_distribution();
    }

    function approveMarkUsage(string memory _purpose) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(keccak256(abi.encodePacked(_purpose)) != keccak256(abi.encodePacked("Advertising")) &&
        keccak256(abi.encodePacked(_purpose)) != keccak256(abi.encodePacked("Marketing")) &&
        keccak256(abi.encodePacked(_purpose)) != keccak256(abi.encodePacked("Promotion")) &&
        keccak256(abi.encodePacked(_purpose)) != keccak256(abi.encodePacked("Sale")) &&
         !isTerminated, "Invalid conditions for mark usage.");

        // Disapprove -  No explicit action required. The require statement effectively disallows approval.
         currentState = State.violated;
         emit StateTransition(State.active, State.violated);

        emit approve_mark_usage();
    }

    function auditRequest(bool _auditRequest) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(_auditRequest && (lastAuditDate == 0 || block.timestamp > lastAuditDate + 365 days), "Invalid audit request conditions.");


        // Authorize audit - No explicit action required.
        lastAuditDate = block.timestamp;
        emit audit_request();
    }

    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}
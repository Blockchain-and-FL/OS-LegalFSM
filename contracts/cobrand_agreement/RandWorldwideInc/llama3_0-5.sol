pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated }
    enum Party { partyA, partyB }

    address payable public partyA;
    address payable public partyB;
    address public hostingParty;

    bool public partyASigned;
    bool public partyBSigned;
    uint public executionDate;
    uint public effectivePeriod;
    uint public endDate;
    bool public isRenewed;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    uint public lastAuditDate;

    event sign_agreement();
    event notify_termination();
    event terminate_agreement();
    event contract_renewed();
    event revenue_distribution();
    event approve_mark_usage();
    event audit_request();
    event StateTransition(State, State);

    constructor() {
        partyA = payable(address("Dassault Systemes"));
        partyB = payable(address("PlanetCAD"));
        partyASigned = false;
        partyBSigned = false;
        executionDate = 946674400; // 2000-11-14
        effectivePeriod = 3 * 365 days;
        endDate = 0;
        isRenewed = false;
        renewPeriod = 12 * 30 days;
        terminationNoticePeriod = 180 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        isTerminated = false;
        hostingParty = partyA;
        lastAuditDate = 0;
        currentState = State.draft;
    }

    function signAgreement(Party actor) public {
        require(currentState == State.draft, "Invalid state transition.");
        require(actor == Party.partyA || actor == Party.partyB, "Unauthorized party.");
        if (actor == Party.partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            endDate = executionDate + effectivePeriod;
        }
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
        currentState = State.active;
    }

    function notifyTermination(Party actor) public {
        require(currentState == State.active, "Invalid state transition.");
        require(actor == Party.partyA || actor == Party.partyB, "Unauthorized party.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement(Party actor) public {
        require(currentState == State.active, "Invalid state transition.");
        require(actor == Party.partyA || actor == Party.partyB, "Unauthorized party.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Termination conditions not met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
        currentState = State.terminated;
    }

    function contractRenewed(Party actor) public {
        require(currentState == State.active, "Invalid state transition.");
        require(actor == Party.partyA || actor == Party.partyB, "Unauthorized party.");
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met.");
        executionDate = block.timestamp;
        isRenewed = true;
        emit contract_renewed();
    }

    function revenueDistribution(Party actor, uint revenueShareForA, uint revenueShareForB, uint revenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(actor == Party.partyA || actor == Party.partyB, "Unauthorized party.");
        require(hostingParty == partyA || hostingParty == partyB, "Invalid hosting party.");
        require(msg.sender == hostingParty, "Unauthorized hosting party.");
        // update revenue share
        // ...
        safeTransfer(payable(partyA), revenueShareForA * revenue);
        safeTransfer(payable(partyB), revenueShareForB * revenue);
        emit revenue_distribution();
    }

    function approveMarkUsage(Party actor, string memory Purpose) public {
        require(currentState == State.active, "Invalid state transition.");
        require(actor == Party.partyA || actor == Party.partyB, "Unauthorized party.");
        require(Purpose != "Advertising" && Purpose != "Marketing" && Purpose != "Promotion" && Purpose != "Sale" && !isTerminated, "Mark usage approval conditions not met.");
        // disapprove mark usage
        // ...
        emit approve_mark_usage();
        emit StateTransition(State.active, State.violated);
        currentState = State.violated;
    }

    function auditRequest(Party actor, bool AuditRequest) public {
        require(currentState == State.active, "Invalid state transition.");
        require(actor == Party.partyA || actor == Party.partyB, "Unauthorized party.");
        require(AuditRequest && (block.timestamp > lastAuditDate + 365 days || lastAuditDate == 0), "Audit request conditions not met.");
        // authorize audit
        // ...
        lastAuditDate = block.timestamp;
        emit audit_request();
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

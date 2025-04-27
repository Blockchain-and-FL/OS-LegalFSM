pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated }
    State public currentState;
    address public partyA;
    address public partyB;
    mapping (address => bool) public partySigned;
    uint public executionDate;
    uint public effectivePeriod;
    uint public endDate;
    bool public isRenewed;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    address public hostingParty;
    uint public lastAuditDate;

    event sign_agreement(address actor);
    event notify_termination();
    event terminate_agreement();
    event contract_renewed();
    event revenue_distribution(address hostingParty, uint revenueShareForA, uint revenueShareForB, uint revenue);
    event approve_mark_usage(address actor, string purpose);
    event audit_request(address actor, bool auditRequest);
    event StateTransition(State from, State to);

    constructor(string memory _partyAName, string memory _partyBName) {
        partyA = payable(address(uint160(uint256(keccak256(abi.encodePacked(_partyAName))))));
        partyB = payable(address(uint160(uint256(keccak256(abi.encodePacked(_partyBName))))));
        partySigned[partyA] = false;
        partySigned[partyB] = false;
        executionDate = block.timestamp;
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

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partySigned[partyA] = true;
        } else {
            partySigned[partyB] = true;
        }
        if (partySigned[partyA] && partySigned[partyB]) {
            endDate = executionDate + effectivePeriod;
        }
        currentState = State.active;
        emit sign_agreement(msg.sender);
        emit StateTransition(State.draft, State.active);
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Termination conditions not met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function contractRenewed() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met.");
        executionDate = block.timestamp;
        isRenewed = true;
        emit contract_renewed();
    }

    function revenueDistribution(address _hostingParty, uint _revenueShareForA, uint _revenueShareForB, uint _revenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(_hostingParty == partyA || _hostingParty == partyB, "Invalid hosting party.");
        require(_hostingParty == msg.sender, "Unauthorized hosting party.");
        // Update revenue share
        // ...
        uint revenueForA = _revenueShareForA * _revenue;
        uint revenueForB = _revenueShareForB * _revenue;
        safeTransfer(payable(partyA), revenueForA);
        safeTransfer(payable(partyB), revenueForB);
        emit revenue_distribution(_hostingParty, _revenueShareForA, _revenueShareForB, _revenue);
    }

    function approveMarkUsage(string memory _purpose) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(keccak256(abi.encodePacked(_purpose)) != keccak256(abi.encodePacked("Advertising")) &&
                keccak256(abi.encodePacked(_purpose)) != keccak256(abi.encodePacked("Marketing")) &&
                keccak256(abi.encodePacked(_purpose)) != keccak256(abi.encodePacked("Promotion")) &&
                keccak256(abi.encodePacked(_purpose)) != keccak256(abi.encodePacked("Sale")) && 
                !isTerminated, "Invalid purpose or terminated.");
        // Disapprove mark usage
        // ...
        currentState = State.violated;
        emit approve_mark_usage(msg.sender, _purpose);
        emit StateTransition(State.active, State.violated);
    }

    function auditRequest(bool _auditRequest) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(_auditRequest && (block.timestamp > lastAuditDate + 365 days || lastAuditDate == 0), "Audit request conditions not met.");
        lastAuditDate = block.timestamp;
        // Authorize audit
        // ...
        emit audit_request(msg.sender, _auditRequest);
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

pragma solidity ^0.8.0;

contract AgreementContract {
    enum State { draft, active, terminated, violated, completed }
    enum Party { partyA, partyB, RBI }
    enum Event {
        sign_agreement,
        contract_renewal_check,
        notify_termination,
        terminate_agreement,
        data_protection_check,
        request_rbi_audit,
        data_loss_detected,
        liability_claim,
        ip_infringement_detected,
        make_payment
    }

    address payable public partyA;
    address payable public partyB;
    address payable public RBI;

    string public partyAName;
    string public partyBName;

    bool public partyASigned;
    bool public partyBSigned;

    uint public serviceStart;
    uint public serviceEnd;
    uint public effectivePeriod;
    uint public terminationNoticePeriod;

    bool public isTerminated;
    uint public terminationNoticeDate;
    uint public terminationDate;

    bool public isRenewed;
    bool public dataProtectionComplied;
    string[] public violations;
    uint public totalLiability;
    uint public maxLiability;
    bool public rbiAuditStatus;

    State public currentState;

    mapping(Event => bool) public events;

    constructor() {
        partyAName = "PC Financial Services Private Limited";
        partyBName = "Mobimagic Co., Ltd.";
        partyASigned = false;
        partyBSigned = false;
        RBI = payable(address(0));
        serviceStart = 1554076800; // "2019-04-01"
        serviceEnd = 1585603200; // "2020-03-30"
        effectivePeriod = 365 days;
        terminationNoticePeriod = 30 days;
        isTerminated = false;
        terminationNoticeDate = 0;
        terminationDate = 0;
        isRenewed = false;
        dataProtectionComplied = true;
        violations = new string[](0);
        totalLiability = 0;
        maxLiability = 10000;
        rbiAuditStatus = false;
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            signDate = block.timestamp;
        }
        currentState = State.active;
        emit EventOccurred(Event.sign_agreement);
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= serviceEnd && !isTerminated, "Invalid transition condition.");
        isRenewed = true;
        serviceEnd += effectivePeriod;
        emit EventOccurred(Event.contract_renewal_check);
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= serviceEnd - terminationNoticePeriod, "Invalid transition condition.");
        terminationNoticeDate = block.timestamp;
        emit EventOccurred(Event.notify_termination);
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= serviceEnd && terminationNoticeDate != 0, "Invalid transition condition.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit EventOccurred(Event.terminate_agreement);
        emit StateTransition(State.active, State.terminated);
    }

    function dataProtectionCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!dataProtectionComplied, "Invalid transition condition.");
        violations.push("Data protection non-compliance");
        totalLiability += calculatePenalty();
        currentState = State.violated;
        emit EventOccurred(Event.data_protection_check);
        emit StateTransition(State.active, State.violated);
    }

    function requestRBIAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == RBI, "Unauthorized party.");
        grantAccessToRecords();
        rbiAuditStatus = true;
        emit EventOccurred(Event.request_rbi_audit);
    }

    function dataLossDetected(bool dataLoss) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(dataLoss, "Invalid transition condition.");
        violations.push("Data retention issue");
        currentState = State.violated;
        emit EventOccurred(Event.data_loss_detected);
        emit StateTransition(State.active, State.violated);
    }

    function liabilityClaim(uint claimAmount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(claimAmount > maxLiability, "Invalid transition condition.");
        violations.push("accumulated loss more than maximum liability");
        currentState = State.violated;
        emit EventOccurred(Event.liability_claim);
        emit StateTransition(State.active, State.violated);
    }

    function ipInfringementDetected() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        violations.push("IP infringement");
        if (block.timestamp >= serviceEnd) {
            isTerminated = true;
        }
        currentState = State.violated;
        emit EventOccurred(Event.ip_infringement_detected);
        emit StateTransition(State.active, State.violated);
    }

    event EventOccurred(Event indexed event);
    event StateTransition(State indexed from, State indexed to);
}

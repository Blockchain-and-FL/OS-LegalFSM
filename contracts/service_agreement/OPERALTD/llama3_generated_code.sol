pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated }
    State public currentState;

    address public partyA;
    address public partyB;
    address public RBI;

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

    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event data_protection_check();
    event request_rbi_audit();
    event data_loss_detected();
    event liability_claim();
    event ip_infringement_detected();
    event StateTransition(State from, State to);

    constructor() {
        partyAName = "PC Financial Services Private Limited";
        partyBName = "Mobimagic Co., Ltd.";
        partyASigned = false;
        partyBSigned = false;
        RBI = address(0);
        serviceStart = 1554076800; // 2019-04-01
        serviceEnd = 1585590400; // 2020-03-30
        effectivePeriod = 365 days;
        terminationNoticePeriod = 30 days;
        isTerminated = false;
        terminationNoticeDate = 0;
        terminationDate = 0;
        isRenewed = false;
        dataProtectionComplied = true;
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
            uint signDate = block.timestamp;
            currentState = State.active;
            emit sign_agreement();
            emit StateTransition(State.draft, State.active);
        }
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > serviceEnd && !isTerminated, "Invalid contract renewal check.");
        isRenewed = true;
        serviceEnd += effectivePeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < serviceEnd - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < serviceEnd && terminationNoticeDate != 0, "Invalid termination.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function dataProtectionCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!dataProtectionComplied, "Data protection complied.");
        violations.push("Data protection non-compliance");
        totalLiability += 100; // applicable penalties
        currentState = State.violated;
        emit data_protection_check();
        emit StateTransition(State.active, State.violated);
    }

    function requestRBIAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == RBI, "Unauthorized party.");
        rbiAuditStatus = true;
        emit request_rbi_audit();
    }

    function dataLossDetected(bool dataLoss) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(dataLoss, "No data loss detected.");
        violations.push("Data retention issue");
        emit data_loss_detected();
    }

    function liabilityClaim(uint totalLiability) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(totalLiability > maxLiability, "Liability claim invalid.");
        violations.push("accumulated loss more than maximum liability");
        currentState = State.violated;
        emit liability_claim();
        emit StateTransition(State.active, State.violated);
    }

    function ipInfringementDetected() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        violations.push("IP infringement");
        if (block.timestamp > serviceEnd) {
            isTerminated = true;
        }
        currentState = State.violated;
        emit ip_infringement_detected();
        emit StateTransition(State.active, State.violated);
    }
}

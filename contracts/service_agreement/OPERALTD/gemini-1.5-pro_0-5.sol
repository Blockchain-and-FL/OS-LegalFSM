pragma solidity ^0.8.0;

contract ServiceAgreement {

    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    address public RBI;

    uint256 public serviceStart;
    uint256 public serviceEnd;
    uint256 public effectivePeriod;

    bool public isTerminated;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;

    bool public isRenewed;

    bool public dataProtectionComplied;
    string[] public violations;

    uint256 public totalLiability;
    uint256 public maxLiability;

    bool public rbiAuditStatus;

    uint256 public signDate;


    event StateTransition(State from, State to);
    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event data_protection_check();
    event request_rbi_audit();
    event data_loss_detected();
    event liability_claim();
    event ip_infringement_detected();


    constructor(address partyAAddress, address partyBAddress) {
        partyA.name = "PC Financial Services Private Limited";
        partyB.name = "Mobimagic Co., Ltd.";
        partyA.wallet = partyAAddress;
        partyB.wallet = partyBAddress;

        serviceStart = 1554076800; // 2019-04-01
        serviceEnd = 1585699200; // 2020-03-30
        effectivePeriod = 365 days;
        terminationNoticePeriod = 30 days;
        maxLiability = 10000;
        dataProtectionComplied = true;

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

        if (partyA.signed && partyB.signed) {
            signDate = block.timestamp;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }

        emit sign_agreement();
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > serviceEnd && !isTerminated, "Renewal conditions not met.");

        isRenewed = true;
        serviceEnd = serviceEnd + effectivePeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < serviceEnd - terminationNoticePeriod, "Too late to notify termination.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < serviceEnd && terminationNoticeDate != 0, "Termination conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function dataProtectionCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(!dataProtectionComplied, "Data protection is complied.");

        violations.push("Data protection non-compliance");
        // Placeholder for calculating penalties - requires further specification
        // totalLiability += penalty; 
        currentState = State.violated;
        emit data_protection_check();
        emit StateTransition(State.active, State.violated);
    }

    function requestRBIAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == RBI, "Only RBI can request audit.");

        rbiAuditStatus = true;
        // Placeholder for granting access - requires further specification
        emit request_rbi_audit();
    }

    function dataLossDetected(bool dataLoss) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(dataLoss, "No data loss reported.");

        violations.push("Data retention issue");
        currentState = State.violated;
        emit data_loss_detected();
        emit StateTransition(State.active, State.violated);
    }

    function liabilityClaim(uint256 liabilityAmount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(liabilityAmount > maxLiability, "Liability within limits.");

        violations.push("accumulated loss more than maximum liability");
        currentState = State.violated;
        emit liability_claim();
        emit StateTransition(State.active, State.violated);
    }


    function ipInfringementDetected() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        violations.push("IP infringement");
        if (block.timestamp > serviceEnd) {
            isTerminated = true;
        }
        currentState = State.violated;
        emit ip_infringement_detected();
        emit StateTransition(State.active, State.violated);
    }


    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}
pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated, expired, completed }

    address public partyA;
    address public partyB;
    address public auditor;

    string public partyAName;
    string public partyBName;

    bool public partyASigned;
    bool public partyBSigned;

    uint public executionDate;
    uint public effectivePeriod;
    bool public isRenewed;
    uint public endDate;
    uint public renewPeriod;
    uint public renewNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public exclusiveOptionDeadline;
    bool public licenseGranted;
    uint public evaluationPeriod;
    uint[] public PDEQuarterlyStatus;
    uint public lastPdeDate;
    string public violationDetails;
    uint public violationDate;
    bool public isTerminated;
    string public territory;
    bool public auditErrors;
    bool public transferRights;
    bool public failSupply;
    uint public salesRoyalty;
    uint[] public salePercentages;

    event sign_agreement();
    event contract_renewal_check();
    event pde_record();
    event pde_violation_check();
    event audit_records();
    event grant_license();
    event transfer_production();
    event post_termination_royalty();
    event brand_infringement();
    event StateTransition(State, State);

    constructor() {
        partyAName = "Depomed, Inc.";
        partyBName = "King Pharmaceuticals, Inc.";
        partyASigned = false;
        partyBSigned = false;
        auditor = address(0);
        executionDate = 0;
        effectivePeriod = 5 * 365 days;
        isRenewed = false;
        endDate = 0;
        renewPeriod = 12 * 30 days;
        renewNoticePeriod = 120 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        exclusiveOptionDeadline = 0;
        licenseGranted = false;
        evaluationPeriod = 30 days;
        PDEQuarterlyStatus = [];
        lastPdeDate = 0;
        violationDetails = "";
        violationDate = 0;
        isTerminated = false;
        territory = "Defined Territory";
        auditErrors = false;
        transferRights = false;
        failSupply = false;
        salesRoyalty = 0;
        salePercentages = [50, 50];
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
            executionDate = block.timestamp;
            exclusiveOptionDeadline = executionDate + 180 days;
            endDate = executionDate + effectivePeriod;
            lastPdeDate = executionDate + 90 days;
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck(bool isRenewNotice) public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate + renewNoticePeriod, "Renewal notice period passed.");
        if (isRenewNotice) {
            isRenewed = true;
            endDate = endDate + renewPeriod;
        } else {
            currentState = State.expire;
            emit StateTransition(State.active, State.expire);
        }
        emit contract_renewal_check();
    }

    function pdeRecord(uint _PDERequirement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > lastPdeDate, "PDE record too early.");
        PDEQuarterlyStatus.push(_PDERequirement);
        lastPdeDate = lastPdeDate + 90 days;
        emit pde_record();
    }

    function pdeViolationCheck(uint[] memory _PDEQuarterlyStatus) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        bool failedThreeTimes = false;
        for (uint i = 0; i < _PDEQuarterlyStatus.length; i++) {
            if (_PDEQuarterlyStatus[i] == 0) {
                failedThreeTimes = true;
                break;
            }
        }
        if (failedThreeTimes) {
            violationDate = block.timestamp;
            violationDetails = "PDE requirements failed in 3 of the last 6 quarters";
            currentState = State.violated;
            emit pde_violation_check();
            emit StateTransition(State.active, State.violated);
        }
    }

    function auditRecords(uint auditFee) public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(auditErrors, "No audit errors.");
        violationDetails = "Audit discrepancies over 5%";
        violationDate = block.timestamp;
        transferTo(payable(auditor), auditFee);
        emit audit_records();
    }

    function grantLicense() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < exclusiveOptionDeadline, "Exclusive option deadline passed.");
        licenseGranted = true;
        emit grant_license();
    }

    function transferProduction(bool failSupply) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(failSupply, "No supply delay.");
        transferRights = true;
        violationDetails = "Production rights transferred due to supply delay";
        emit transfer_production();
    }

    function postTerminationRoyalty(uint salesRoyalty, uint[] memory _salePercentages) public payable {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        salePercentages = _salePercentages;
        transferTo(payable(partyA), salesRoyalty * salePercentages[0]);
        transferTo(payable(partyB), salesRoyalty * salePercentages[1]);
        emit post_termination_royalty();
    }

    function brandInfringement(bool brandInfringement) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(brandInfringement, "No brand infringement.");
        violationDetails = "Trademark usage post-termination";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit brand_infringement();
        emit StateTransition(State.terminated, State.violated);
    }

    function transferTo(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

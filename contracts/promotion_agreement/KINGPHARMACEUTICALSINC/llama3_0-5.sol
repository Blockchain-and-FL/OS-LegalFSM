pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, violated, expired, completed }

    address public partyA;
    address public partyB;
    address public auditor;

    string public territory;
    bool public partyA_signed;
    bool public partyB_signed;
    bool public licenseGranted;
    bool public isRenewed;
    bool public isTerminated;
    bool public auditErrors;
    bool public transferRights;
    bool public failSupply;

    uint public executionDate;
    uint public effectivePeriod;
    uint public endDate;
    uint public renewPeriod;
    uint public renewNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public exclusiveOptionDeadline;
    uint public lastPdeDate;

    uint public salesRoyalty;
    uint[] public salePercentages;

    string public violationDetails;
    uint public violationDate;

    PDEQuarterlyStatus[] public pdeQuarterlyStatus;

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
        partyA = payable(msg.sender);
        partyB = payable(msg.sender);
        auditor = payable(address(0));
        territory = "Defined Territory";
        partyA_signed = false;
        partyB_signed = false;
        licenseGranted = false;
        isRenewed = false;
        isTerminated = false;
        auditErrors = false;
        transferRights = false;
        failSupply = false;
        executionDate = 0;
        effectivePeriod = 5 * 365 days;
        endDate = 0;
        renewPeriod = 12 * 30 days;
        renewNoticePeriod = 120 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        exclusiveOptionDeadline = 0;
        lastPdeDate = 0;
        salesRoyalty = 0;
        salePercentages = [50, 50];
        violationDetails = "";
        violationDate = 0;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyA_signed = true;
        } else {
            partyB_signed = true;
        }
        if (partyA_signed && partyB_signed) {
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
            currentState = State.expired;
            emit StateTransition(State.active, State.expired);
        }
        emit contract_renewal_check();
    }

    function pdeRecord(PDEQuarterlyStatus[] memory _pdeQuarterlyStatus) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > lastPdeDate, "PDE record submission too early.");
        for (uint i = 0; i < _pdeQuarterlyStatus.length; i++) {
            pdeQuarterlyStatus.push(_pdeQuarterlyStatus[i]);
        }
        lastPdeDate = lastPdeDate + 90 days;
        emit pde_record();
    }

    function pdeViolationCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        bool failedThreeTimes = false;
        for (uint i = 0; i < pdeQuarterlyStatus.length; i++) {
            if (pdeQuarterlyStatus[i] == PDEQuarterlyStatus.Failure) {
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

    function auditRecords(uint auditFee) public payable{
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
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
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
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

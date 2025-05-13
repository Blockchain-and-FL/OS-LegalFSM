pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, terminated, violated, expired }
    State public currentState;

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

    event SignAgreement(address actor);
    event ContractRenewalCheck(bool isRenewNotice);
    event PDERecord(uint[] PDEQuarterlyStatus);
    event PDEViolationCheck();
    event AuditRecords(uint auditFee);
    event GrantLicense();
    event TransferProduction(bool failSupply);
    event PostTerminationRoyalty(uint salesRoyalty, uint[] salePercentages);
    event BrandInfringement(bool brandInfringement);
    event StateTransition(State from, State to);

    constructor() {
        partyAName = "Depomed, Inc.";
        partyBName = "King Pharmaceuticals, Inc.";
        partyASigned = false;
        partyBSigned = false;
        auditor = address(0);
        territory = "Defined Territory";
        salesRoyalty = 0;
        salePercentages = [50, 50];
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
            executionDate = block.timestamp;
            exclusiveOptionDeadline = executionDate + 180 days;
            endDate = executionDate + effectivePeriod;
            lastPdeDate = executionDate + 90 days;
            currentState = State.active;
        }
        emit SignAgreement(msg.sender);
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
        }
        emit ContractRenewalCheck(isRenewNotice);
        emit StateTransition(State.active, currentState);
    }

    function pdeRecord(uint[] memory PDEQuarterlyStatus) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > lastPdeDate, "PDE record not due yet.");
        for (uint i = 0; i < PDEQuarterlyStatus.length; i++) {
            PDEQuarterlyStatus.push(PDEQuarterlyStatus[i]);
        }
        lastPdeDate = lastPdeDate + 90 days;
        emit PDERecord(PDEQuarterlyStatus);
    }

    function pdeViolationCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        bool pdeFailed = false;
        uint count = 0;
        for (uint i = 0; i < PDEQuarterlyStatus.length; i++) {
            if (PDEQuarterlyStatus[i] == 0) {
                count++;
                if (count >= 3) {
                    pdeFailed = true;
                    break;
                }
            }
        }
        if (pdeFailed) {
            violationDate = block.timestamp;
            violationDetails = "PDE requirements failed in 3 of the last 6 quarters";
            currentState = State.violated;
        }
        emit PDEViolationCheck();
        emit StateTransition(State.active, currentState);
    }

    function auditRecords(uint auditFee) public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(auditErrors, "No audit errors.");
        violationDetails = "Audit discrepancies over 5%";
        violationDate = block.timestamp;
        transferTo(payable(auditor), auditFee);
        emit AuditRecords(auditFee);
    }

    function grantLicense() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < exclusiveOptionDeadline, "License grant deadline passed.");
        licenseGranted = true;
        emit GrantLicense();
    }

    function transferProduction(bool failSupply) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(failSupply, "No production failure.");
        transferRights = true;
        violationDetails = "Production rights transferred due to supply delay";
        emit TransferProduction(failSupply);
    }

    function postTerminationRoyalty(uint salesRoyalty, uint[] memory salePercentages) public payable {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        salePercentages = salePercentages;
        uint royaltyA = salesRoyalty * salePercentages[0] / 100;
        uint royaltyB = salesRoyalty * salePercentages[1] / 100;
        transferTo(payable(partyA), royaltyA);
        transferTo(payable(partyB), royaltyB);
        emit PostTerminationRoyalty(salesRoyalty, salePercentages);
    }

    function brandInfringement(bool brandInfringement) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(brandInfringement, "No brand infringement.");
        violationDetails = "Trademark usage post-termination";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit BrandInfringement(brandInfringement);
        emit StateTransition(State.terminated, State.violated);
    }
}

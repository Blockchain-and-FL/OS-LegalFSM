// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated, Violated, Expired }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA = Party("Depomed, Inc.", 0xAbc...123, false);
    Party public partyB = Party("King Pharmaceuticals, Inc.", 0xDef...456, false);

    address public auditor;
    uint256 public executionDate;
    uint256 public effectivePeriod = 5 * 365 days;
    bool public isRenewed = false;
    uint256 public endDate;
    uint256 public renewPeriod = 12 * 30 days;
    uint256 public renewNoticePeriod = 120 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public exclusiveOptionDeadline;
    bool public licenseGranted = false;
    uint256 public evaluationPeriod = 30 days;
    string[] public PDEQuarterlyStatus;
    uint256 public lastPdeDate;
    string public violationDetails;
    uint256 public violationDate;
    bool public isTerminated = false;
    string public territory = "Defined Territory";
    bool public auditErrors = false;
    bool public transferRights = false;
    bool public failSupply = false;
    uint256 public salesRoyalty;
    uint256[] public salePercentages = [50, 50];

    event StateTransition(State from, State to);
    event SignAgreement();
    event ContractRenewalCheck();
    event PdeRecord();
    event PdeViolationCheck();
    event AuditRecords();
    event GrantLicense();
    event TransferProduction();
    event PostTerminationRoyalty();
    event BrandInfringement();

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            exclusiveOptionDeadline = executionDate + 180 days;
            endDate = executionDate + effectivePeriod;
            lastPdeDate = executionDate + 90 days;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit SignAgreement();
    }

    function contractRenewalCheck(bool isRenewNotice) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp >= endDate - renewNoticePeriod && block.timestamp <= endDate, "Outside renewal notice period.");
        if (isRenewNotice) {
            isRenewed = true;
            endDate += renewPeriod;
        } else {
            currentState = State.Expired;
            emit StateTransition(State.Active, State.Expired);
        }
        emit ContractRenewalCheck();
    }

    function pdeRecord(string memory _PDERequirementPerSeason) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp > lastPdeDate, "PDE record period has not passed.");
        PDEQuarterlyStatus.push(_PDERequirementPerSeason);
        lastPdeDate += 90 days;
        emit PdeRecord();
    }

    function pdeViolationCheck() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        uint failureCount = 0;
        for (uint i = PDEQuarterlyStatus.length; i > 0 && i > PDEQuarterlyStatus.length - 6; i--) {
            if (keccak256(abi.encodePacked(PDEQuarterlyStatus[i - 1])) == keccak256(abi.encodePacked("Failure"))) {
                failureCount++;
            }
        }
        require(failureCount >= 3, "PDE violation not met.");
        violationDate = block.timestamp;
        violationDetails = "PDE requirements failed in 3 of the last 6 quarters";
        currentState = State.Violated;
        emit StateTransition(State.Active, State.Violated);
        emit PdeViolationCheck();
    }

    function auditRecords(uint256 auditFee) public onlyParty payable {
        require(currentState == State.Active, "Invalid state transition.");
        require(auditErrors, "No audit errors.");
        violationDetails = "Audit discrepancies over 5%";
        violationDate = block.timestamp;
        payable(auditor).transfer(auditFee);
        emit AuditRecords();
    }

    function grantLicense() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= exclusiveOptionDeadline, "Exclusive option deadline passed.");
        licenseGranted = true;
        emit GrantLicense();
    }

    function transferProduction(bool _failSupply) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(_failSupply, "Supply failure not indicated.");
        transferRights = true;
        violationDetails = "Production rights transferred due to supply delay";
        emit TransferProduction();
    }

    function postTerminationRoyalty(uint256 _salesRoyalty, uint256[] memory _salePercentages) public payable {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        salePercentages = _salePercentages;
        uint256 amountA = (_salesRoyalty * salePercentages[0]) / 100;
        uint256 amountB = (_salesRoyalty * salePercentages[1]) / 100;
        payable(partyA.wallet).transfer(amountA);
        payable(partyB.wallet).transfer(amountB);
        emit PostTerminationRoyalty();
    }

    function brandInfringement(bool brandInfringement) public onlyParty {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(brandInfringement, "Brand infringement not indicated.");
        violationDetails = "Trademark usage post-termination";
        violationDate = block.timestamp;
        currentState = State.Violated;
        emit StateTransition(State.Terminated, State.Violated);
        emit BrandInfringement();
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    struct Party {
        string name;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    address public auditor;
    uint256 public executionDate;
    uint256 public effectivePeriod = 5 * 365 days;
    bool public isRenewed;
    uint256 public endDate;
    uint256 public renewPeriod = 12 * 30 days;
    uint256 public renewNoticePeriod = 120 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public exclusiveOptionDeadline;
    bool public licenseGranted;
    uint256 public evaluationPeriod = 30 days;
    uint256[] public PDEQuarterlyStatus;
    uint256 public lastPdeDate;
    string public violationDetails;
    uint256 public violationDate;
    bool public isTerminated;
    string public territory = "Defined Territory";
    bool public auditErrors;
    bool public transferRights;
    bool public failSupply;
    uint256 public salesRoyalty;
    uint256[] public salePercentages = [50, 50];

    enum State {Draft, Active, Violated, Expired, Terminated}
    State public currentState;

    event StateChanged(State newState);
    event AgreementSigned(address party);
    event RenewedContract();
    event PDERecordAdded(uint256 record);
    event ViolationOccurred(string details, uint256 date);
    event LicenseGranted();
    event ProductionRightsTransferred(string details);
    event PostTerminationRoyaltyPaid(uint256 amountA, uint256 amountB);

    constructor() {
        partyA = Party("Depomed, Inc.", false);
        partyB = Party("King Pharmaceuticals, Inc.", false);
        currentState = State.Draft;
    }

    modifier onlyParties() {
        require(msg.sender == address(partyA) || msg.sender == address(partyB), "Not Authorized");
        _;
    }

    modifier inState(State state) {
        require(currentState == state, "Invalid state");
        _;
    }

    modifier checkRenewNoticePeriod() {
        require(block.timestamp <= endDate + renewNoticePeriod, "Out of renewal notice period");
        _;
    }

    modifier withinPeriod(uint256 period) {
        require(block.timestamp >= period, "Outside required period");
        _;
    }

    function signAgreement() public onlyParties inState(State.Draft) {
        if (msg.sender == address(partyA)) {
            partyA.signed = true;
        } else if (msg.sender == address(partyB)) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            exclusiveOptionDeadline = executionDate + 180 days;
            endDate = executionDate + effectivePeriod;
            lastPdeDate = executionDate + 90 days;
            currentState = State.Active;
            emit StateChanged(currentState);
        }
        emit AgreementSigned(msg.sender);
    }

    function contractRenewalCheck(bool isRenewNotice) public inState(State.Active) checkRenewNoticePeriod {
        if (isRenewNotice) {
            isRenewed = true;
            endDate += renewPeriod;
            emit RenewedContract();
        } else {
            currentState = State.Expired;
            emit StateChanged(currentState);
        }
    }

    function pdeRecord(uint256 _PDERequirementPerSeason) public inState(State.Active) {
        require(msg.sender == address(partyA), "Unauthorized");
        require(block.timestamp > lastPdeDate, "Before last PDE date");
        PDEQuarterlyStatus.push(_PDERequirementPerSeason);
        lastPdeDate += 90 days;
        emit PDERecordAdded(_PDERequirementPerSeason);
    }

    function pdeViolationCheck() public inState(State.Active) {
        require(msg.sender == address(partyA), "Unauthorized");
        if (getRecentPDEFailures() >= 3) {
            violationDate = block.timestamp;
            violationDetails = "PDE requirements failed in 3 of the last 6 quarters";
            currentState = State.Violated;
            emit ViolationOccurred(violationDetails, violationDate);
        }
    }

    function auditRecords(uint256 auditFee) public inState(State.Active) {
        require(auditErrors, "No audit errors");
        violationDetails = "Audit discrepancies over 5%";
        violationDate = block.timestamp;
        payable(auditor).transfer(auditFee);
        emit ViolationOccurred(violationDetails, violationDate);
    }

    function grantLicense() public inState(State.Active) {
        require(msg.sender == address(partyB), "Unauthorized");
        require(block.timestamp <= exclusiveOptionDeadline, "After deadline");
        licenseGranted = true;
        emit LicenseGranted();
    }

    function transferProduction(bool _failSupply) public inState(State.Active) {
        require(msg.sender == address(partyB), "Unauthorized");
        require(_failSupply, "Supply meets requirements");
        transferRights = true;
        violationDetails = "Production rights transferred due to supply delay";
        emit ProductionRightsTransferred(violationDetails);
    }

    function postTerminationRoyalty(uint256 _salesRoyalty, uint256[] calldata _salePercentages) public inState(State.Terminated) {
        require(msg.sender == address(partyA), "Unauthorized");
        require(_salePercentages.length == 2, "Invalid percent array");
        salePercentages = _salePercentages;
        uint256 paymentA = _salesRoyalty * salePercentages[0] / 100;
        uint256 paymentB = _salesRoyalty * salePercentages[1] / 100;
        payable(address(partyA)).transfer(paymentA);
        payable(address(partyB)).transfer(paymentB);
        emit PostTerminationRoyaltyPaid(paymentA, paymentB);
    }

    function brandInfringement(bool brandInfringementDetected) public inState(State.Terminated) {
        require(brandInfringementDetected, "No infringement detected");
        violationDetails = "Trademark usage post-termination";
        violationDate = block.timestamp;
        currentState = State.Violated;
        emit ViolationOccurred(violationDetails, violationDate);
    }

    function getRecentPDEFailures() internal view returns(uint256) {
        uint256 failures = 0;
        uint256 bottomBound = PDEQuarterlyStatus.length >= 6 ? PDEQuarterlyStatus.length - 6 : 0;
        for (uint256 i = PDEQuarterlyStatus.length; i > bottomBound; i--) {
            if (PDEQuarterlyStatus[i - 1] < requiredPDEValue()) failures++;
        }
        return failures;
    }

    function requiredPDEValue() internal pure returns(uint256) {
        return 100; // Placeholder value for PDE requirements
    }
}

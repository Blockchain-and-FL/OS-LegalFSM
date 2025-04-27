pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address public partyA;
    address public partyB;
    bool public partyASigned;
    bool public partyBSigned;
    uint public signDate;
    uint public executionDate;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    uint public procurementPercentage;
    bool public sourceCodeAccess;
    uint public sourceCodeAccessDate;
    uint public stopMaintainNoticeDate;
    string public violationDetails;
    uint public violationDate;
    bool public isViolated;
    uint public revenueSharePercentage;
    bool public maintenanceStatus;

    // Events
    event SignAgreement(address indexed party);
    event CalculateRevenueShare(uint revenueShareFee);
    event NotifyTerminateMaintenance(uint stopMaintainNoticeDate);
    event TerminateMaintenance();
    event LicenseViolation(string violationDetails, uint violationDate);
    event NotifyTermination(uint terminationNoticeDate);
    event TerminateAgreement(uint terminationDate);
    event AutoTerminateAgreement(uint terminationDate);
    event RequestSourceCodeAccess(uint sourceCodeAccessDate);
    event UnauthorizedUse(string violationDetails, uint violationDate);

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only party A can perform this action");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only party B can perform this action");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only either party can perform this action");
        _;
    }

    // Constructor
    constructor() {
        partyA = address("SAP AFRICA");
        partyB = address("TELKOM");
        executionDate = 1364697600; // 2013-03-31
        terminationNoticePeriod = 30 days;
        revenueSharePercentage = 10;
        maintenanceStatus = true;
    }

    // on draft state
    function signAgreement() public {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            signDate = block.timestamp;
            emit SignAgreement(msg.sender);
        }
    }

    // on active state
    function calculateRevenueShare(uint totalGrossRevenue, uint procurementPercentage) public onlyPartyB {
        if (procurementPercentage >= 60 && procurementPercentage <= 79) {
            revenueSharePercentage = 9;
        } else if (procurementPercentage >= 80) {
            revenueSharePercentage = 8;
        }
        uint revenueShareFee = totalGrossRevenue * revenueSharePercentage / 100;
        payable(partyA).transfer(revenueShareFee);
        emit CalculateRevenueShare(revenueShareFee);
    }

    function notifyTerminateMaintenance() public onlyPartyB {
        require(stopMaintainNoticeDate == 0, "Stop maintain notice date already set");
        stopMaintainNoticeDate = block.timestamp;
        emit NotifyTerminateMaintenance(stopMaintainNoticeDate);
    }

    function terminateMaintenance() public onlyPartyB {
        require(stopMaintainNoticeDate != 0 && block.timestamp - stopMaintainNoticeDate >= 90 days, "Cannot terminate maintenance yet");
        maintenanceStatus = false;
        emit TerminateMaintenance();
    }

    function licenseViolation(string memory violationType) public onlyEitherParty {
        require(violationType == "source_code_disclosure" || violationType == "unauthorized_copy", "Invalid violation type");
        violationDetails = violationType;
        violationDate = block.timestamp;
        isViolated = true;
        emit LicenseViolation(violationDetails, violationDate);
    }

    function notifyTermination() public onlyPartyB {
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination(terminationNoticeDate);
    }

    function terminateAgreement() public onlyPartyB {
        require(terminationNoticeDate != 0 && block.timestamp - terminationNoticeDate >= terminationNoticePeriod, "Cannot terminate agreement yet");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit TerminateAgreement(terminationDate);
    }

    function autoTerminateAgreement(bool isBankrupt) public onlyEitherParty {
        require(isBankrupt, "Party is not bankrupt");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit AutoTerminateAgreement(terminationDate);
    }

    function requestSourceCodeAccess() public onlyPartyB {
        sourceCodeAccess = true;
        sourceCodeAccessDate = block.timestamp;
        emit RequestSourceCodeAccess(sourceCodeAccessDate);
    }

    function unauthorizedUse(bool unauthorizedUsage) public onlyPartyB {
        require(unauthorizedUsage, "No unauthorized usage");
        violationDetails = "Unauthorized use of SOFTWARE or Source Code";
        violationDate = block.timestamp;
        isViolated = true;
        emit UnauthorizedUse(violationDetails, violationDate);
    }
}

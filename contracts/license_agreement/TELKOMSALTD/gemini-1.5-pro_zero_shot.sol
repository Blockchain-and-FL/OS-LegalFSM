pragma solidity ^0.8.0;

contract Agreement {

    struct Party {
        string name;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    uint256 public signDate;
    uint256 public executionDate;
    uint256 public terminationNoticePeriod = 30 days; // 30 days in seconds
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    uint256 public procurementPercentage;
    bool public sourceCodeAccess;
    uint256 public sourceCodeAccessDate;
    uint256 public stopMaintainNoticeDate;
    string public violationDetails;
    uint256 public violationDate;
    bool public isViolated;
    uint256 public revenueSharePercentage = 10 * 10**16; // 10% represented as a fixed-point number
    bool public maintenanceStatus = true;


    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    constructor() {
        partyA.name = "SAP AFRICA";
        partyB.name = "TELKOM";
        executionDate = 1364688000; // 2013-03-31 in Unix timestamp
        currentState = State.Draft;
    }

    modifier onlyParty(string memory _partyName) {
        require(
            keccak256(bytes(msg.sender)) == keccak256(bytes(_partyName)),
            "Unauthorized party"
        );
        _;
    }



    event StateChanged(State newState);
    event RevenueShareCalculated(uint256 amount);
    event TerminationNotified();
    event MaintenanceTerminated();
    event LicenseViolation(string violationType);
    event SourceCodeAccessRequested();
    event UnauthorizedUseDetected();

    function signAgreement() external {
        require(currentState == State.Draft, "Invalid state");

        if (msg.sender == partyA.name) {
            partyA.signed = true;
        } else if (msg.sender == partyB.name) {
            partyB.signed = true;
        } else {
            revert("Unauthorized party");
        }

        if (partyA.signed && partyB.signed) {
            signDate = block.timestamp;
            currentState = State.Active;
            emit StateChanged(State.Active);
        }
    }

    function calculateRevenueShare(uint256 _totalGrossRevenue, uint256 _procurementPercentage) external onlyParty(partyB.name) {
        require(currentState == State.Active, "Invalid state");

        procurementPercentage = _procurementPercentage;

        if (_procurementPercentage >= 60 && _procurementPercentage <= 79) {
            revenueSharePercentage = 9 * 10**16;
        } else if (_procurementPercentage >= 80) {
            revenueSharePercentage = 8 * 10**16;
        }

        uint256 revenueShareFee = (_totalGrossRevenue * revenueSharePercentage) / 10**18;
        // In a real scenario, use a safe transfer mechanism
        (bool sent, ) = payable(partyA.name).call{value: revenueShareFee}(""); // Placeholder - unsafe in a real-world scenario
        require(sent, "Failed to transfer revenue share");
        emit RevenueShareCalculated(revenueShareFee); 
    }

    function notifyTerminateMaintenance() external onlyParty(partyB.name) {
        require(currentState == State.Active, "Invalid state");
        require(stopMaintainNoticeDate == 0, "Already notified");
        stopMaintainNoticeDate = block.timestamp;
    }


    function terminateMaintenance() external onlyParty(partyB.name) {
        require(currentState == State.Active, "Invalid state");
        require(block.timestamp >= stopMaintainNoticeDate + 3 * 30 days, "Too early to terminate"); // Assuming a 30-day month in seconds
        maintenanceStatus = false;
        emit MaintenanceTerminated();
    }


    function licenseViolation(string calldata _violationType) external  {
        require(currentState == State.Active, "Invalid state");
        require(
            keccak256(bytes(_violationType)) == keccak256(bytes("source_code_disclosure")) ||
            keccak256(bytes(_violationType)) == keccak256(bytes("unauthorized_copy")),
            "Invalid violation type"
        );

        violationDetails = _violationType;
        violationDate = block.timestamp;
        isViolated = true;
        currentState = State.Violated;
         emit StateChanged(State.Violated);
        emit LicenseViolation(_violationType);
    }

    function notifyTermination() external onlyParty(partyB.name) {
        require(currentState == State.Active, "Invalid state");
        terminationNoticeDate = block.timestamp;
         emit TerminationNotified();
    }


    function terminateAgreement() external {
        require(currentState == State.Active, "Invalid state");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Too early to terminate");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
         emit StateChanged(State.Terminated);


    }

    // auto_terminate_agreement
      function autoTerminateAgreement(bool _isBankrupt) external {
        require(currentState == State.Active, "Invalid state");
        require(_isBankrupt, "Not bankrupt");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
         emit StateChanged(State.Terminated);
    }


    function requestSourceCodeAccess() external onlyParty(partyB.name) {
        require(currentState == State.Active, "Invalid state");
        sourceCodeAccess = true;
        sourceCodeAccessDate = block.timestamp;
         emit SourceCodeAccessRequested();
    }


    function unauthorizedUse(bool _unauthorizedUsage) external onlyParty(partyB.name) {  // Fixed: Added parameter, corrected guard
        require(currentState == State.Active, "Invalid state");
        require(_unauthorizedUsage, "No unauthorized usage reported"); // Corrected guard

        violationDate = block.timestamp;
        violationDetails = "Unauthorized use of SOFTWARE or Source Code";
        isViolated = true;
        currentState = State.Violated;
         emit StateChanged(State.Violated);
        emit UnauthorizedUseDetected();
    }


}
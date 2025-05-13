pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public signDate;
    uint256 public executionDate;
    uint256 public terminationNoticePeriod = 30 days;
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
    uint256 public revenueSharePercentage = 10 * 100; // Store as basis points (e.g., 10% is 1000)
    bool public maintenanceStatus = true;


    event StateTransition(State from, State to);
    event sign_agreement();
    event calculate_revenue_share();
    event notify_terminate_maintenance();
    event terminate_maintenance();
    event license_violation();
    event notify_termination();
    event terminate_agreement();
    event auto_terminate_agreement();
    event request_source_code_access();
    event unauthorized_use();
    event make_payment(); // Included for completeness


    constructor(address _partyAAddress, address _partyBAddress) {
        partyA.name = "SAP AFRICA";
        partyB.name = "TELKOM";
        partyA.wallet = _partyAAddress;
        partyB.wallet = _partyBAddress;
        executionDate = 1364726400; // March 31, 2013, as a Unix timestamp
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

    function calculateRevenueShare(uint256 totalGrossRevenue, uint256 _procurementPercentage) public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        procurementPercentage = _procurementPercentage;

        if (_procurementPercentage >= 60 && _procurementPercentage <= 79) {
            revenueSharePercentage = 9 * 100;
        } else if (_procurementPercentage >= 80) {
            revenueSharePercentage = 8 * 100;
        }

        uint256 revenueShareFee = (totalGrossRevenue * revenueSharePercentage) / 10000;  // Divide by 10000 for basis points
        transferTo(payable(partyA.wallet), revenueShareFee);  // Assuming transferTo is defined
        emit calculate_revenue_share();
    }


    function notifyTerminateMaintenance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(stopMaintainNoticeDate == 0, "Already notified.");

        stopMaintainNoticeDate = block.timestamp;
        emit notify_terminate_maintenance();
    }

    function terminateMaintenance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp >= stopMaintainNoticeDate + 3 * 30 days,  "Too early to terminate maintenance."); // Approx 3 months

        maintenanceStatus = false;
        emit terminate_maintenance();
    }

    function licenseViolation(string memory violationType) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(
            keccak256(bytes(violationType)) == keccak256(bytes("source_code_disclosure")) ||
            keccak256(bytes(violationType)) == keccak256(bytes("unauthorized_copy")),
            "Invalid violation type"
        );

        violationDetails = violationType;
        violationDate = block.timestamp;
        isViolated = true;
        currentState = State.violated;
        emit license_violation();
        emit StateTransition(State.active, State.violated);
    }


 function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }


    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination notice period not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function autoTerminateAgreement(bool isBankrupt) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(isBankrupt, "Not bankrupt");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit auto_terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }


    function requestSourceCodeAccess() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        sourceCodeAccess = true;
        sourceCodeAccessDate = block.timestamp;
        emit request_source_code_access();
    }


    function unauthorizedUse(bool unauthorizedUsage) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(unauthorizedUsage, "Usage not unauthorized");


        violationDate = block.timestamp;
        violationDetails = "Unauthorized use of SOFTWARE or Source Code";
        isViolated = true;
        currentState = State.violated;
        emit unauthorized_use();
        emit StateTransition(State.active, State.violated);
    }


    // Helper function (replace with a proper safe transfer mechanism)
    function transferTo(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed");
    }


}
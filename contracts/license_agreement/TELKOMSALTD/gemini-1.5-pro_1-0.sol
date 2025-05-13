// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, terminated, violated }
    State public currentState;

    address payable public partyA;
    string public partyAName;
    bool public partyASigned;

    address payable public partyB;
    string public partyBName;
    bool public partyBSigned;

    uint256 public signDate;
    uint256 public executionDate;
    uint256 public terminationNoticePeriod;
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
    uint256 public revenueSharePercentage;
    bool public maintenanceStatus;


    constructor() {
        partyAName = "SAP AFRICA";
        partyBName = "TELKOM";
        executionDate = 1364688000; //"2013-03-31"
        terminationNoticePeriod = 30 days;
        revenueSharePercentage = 10;
        maintenanceStatus = true;
        currentState = State.draft;
    }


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
    event make_payment();



    function transferTo(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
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
            signDate = block.timestamp;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();

    }

    function calculateRevenueShare(uint256 totalGrossRevenue, uint256 newProcurementPercentage) public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");

        procurementPercentage = newProcurementPercentage;

        if (procurementPercentage >= 60 && procurementPercentage <= 79) {
            revenueSharePercentage = 9;
        } else if (procurementPercentage >= 80) {
            revenueSharePercentage = 8;
        }

        uint256 revenueShareFee = (totalGrossRevenue * revenueSharePercentage) / 100;
        transferTo(partyA, revenueShareFee);
        emit calculate_revenue_share();
    }

    function notifyTerminateMaintenance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(stopMaintainNoticeDate == 0, "Already notified.");

        stopMaintainNoticeDate = block.timestamp;
        emit notify_terminate_maintenance();
    }

    function terminateMaintenance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= stopMaintainNoticeDate + 3 * 30 days, "Too early to terminate maintenance.");

        maintenanceStatus = false;
        emit terminate_maintenance();
    }

    function licenseViolation(string memory violationType) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(
            keccak256(bytes(violationType)) == keccak256(bytes("source_code_disclosure")) ||
            keccak256(bytes(violationType)) == keccak256(bytes("unauthorized_copy")),
            "Invalid violation type."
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
        require(msg.sender == partyB, "Unauthorized party.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination notice period not over.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function autoTerminateAgreement(bool isBankrupt) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(isBankrupt, "Not bankrupt.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit auto_terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }


    function requestSourceCodeAccess() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");

        sourceCodeAccess = true;
        sourceCodeAccessDate = block.timestamp;
        emit request_source_code_access();
    }

    function unauthorizedUse(bool unauthorizedUsage) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(unauthorizedUsage, "Usage not unauthorized");

        violationDate = block.timestamp;
        violationDetails = "Unauthorized use of SOFTWARE or Source Code";
        isViolated = true;
        currentState = State.violated;
        emit unauthorized_use();
        emit StateTransition(State.active, State.violated);
    }


 function setPartyAWallet(address payable _partyA) public {
        require(partyA==address(0), "Party A wallet already set");
     partyA = _partyA;   
    }

 function setPartyBWallet(address payable _partyB) public {
        require(partyB==address(0), "Party B wallet already set");
        partyB = _partyB;
    }

}
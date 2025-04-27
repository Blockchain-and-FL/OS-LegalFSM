// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {
    // State definitions
    enum State { Draft, Active, Terminated, Violated }
    
    // Party information
    struct Party {
        string name;
        bool signed;
    }
    
    Party public partyA = Party("SAP AFRICA", false);
    Party public partyB = Party("TELKOM", false);
    
    // State variables
    State public currentState = State.Draft;
    address public owner;
    
    // Contract details
    uint256 public signDate;
    uint256 public executionDate = 1679932800; // 2013-03-31
    uint256 public terminationNoticePeriod = 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated = false;
    uint256 public procurementPercentage = 0;
    bool public sourceCodeAccess = false;
    uint256 public sourceCodeAccessDate;
    uint256 public stopMaintainNoticeDate;
    string public violationDetails;
    uint256 public violationDate;
    bool public isViolated = false;
    uint256 public revenueSharePercentage = 10;
    bool public maintenanceStatus = true;

    // Events
    event AgreementSigned(address actor);
    event RevenueShareCalculated(uint256 revenueShareFee);
    event MaintenanceTerminated();
    event LicenseViolation(string violationType);
    event TerminationNoticeRecorded();
    event AgreementTerminated();
    event SourceCodeAccessRequested();
    event UnauthorizedUseViolation();

    modifier onlyParty() {
        require(msg.sender == owner || msg.sender == address(this), "Not authorized");
        _;
    }
    
    constructor() {
        owner = msg.sender;
    }

    // Functions related to FSM transitions
    function signAgreement() external onlyParty {
        require(currentState == State.Draft, "Not in Draft state");
        
        if (msg.sender == owner) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
        }
        
        emit AgreementSigned(msg.sender);
        
        if (partyA.signed && partyB.signed) {
            signDate = block.timestamp;
            currentState = State.Active;
        }
    }

    function calculateRevenueShare(uint256 totalGrossRevenue, uint256 procurementPercentage) external {
        require(currentState == State.Active, "Not in Active state");
        require(msg.sender == address(this), "Not authorized");
        
        if (procurementPercentage >= 60 && procurementPercentage <= 79) {
            revenueSharePercentage = 9;
        } else if (procurementPercentage >= 80) {
            revenueSharePercentage = 8;
        }
        
        uint256 revenueShareFee = (totalGrossRevenue * revenueSharePercentage) / 100;
        Address.sendValue(payable(owner), revenueShareFee); // pseudo-code for transfer
        
        emit RevenueShareCalculated(revenueShareFee);
    }

    function notifyTerminateMaintenance() external {
        require(currentState == State.Active, "Not in Active state");
        require(stopMaintainNoticeDate == 0, "Stop maintain notice already given");
        
        stopMaintainNoticeDate = block.timestamp;
    }

    function terminateMaintenance() external {
        require(currentState == State.Active, "Not in Active state");
        require(block.timestamp >= stopMaintainNoticeDate + 90 days, "Three months have not passed since notice");

        maintenanceStatus = false;
        emit MaintenanceTerminated();
    }

    function notifyTermination() external {
        require(currentState == State.Active, "Not in Active state");

        terminationNoticeDate = block.timestamp;
        emit TerminationNoticeRecorded();
    }

    function terminateAgreement() external {
        require(currentState == State.Active, "Not in Active state");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination notice period not passed");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit AgreementTerminated();
    }

    function autoTerminateAgreement(bool isBankrupt) external {
        require(currentState == State.Active, "Not in Active state");
        require(isBankrupt, "Party is not bankrupt");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit AgreementTerminated();
    }

    function requestSourceCodeAccess() external {
        require(currentState == State.Active, "Not in Active state");

        sourceCodeAccess = true;
        sourceCodeAccessDate = block.timestamp;
        emit SourceCodeAccessRequested();
    }

    function licenseViolation(string calldata violationType) external onlyParty {
        require(currentState == State.Active, "Not in Active state");
        require(
            keccak256(abi.encodePacked(violationType)) == keccak256(abi.encodePacked("source_code_disclosure")) ||
            keccak256(abi.encodePacked(violationType)) == keccak256(abi.encodePacked("unauthorized_copy")),
            "Invalid violation type"
        );

        violationDetails = violationType;
        violationDate = block.timestamp;
        isViolated = true;
        currentState = State.Violated;
        emit LicenseViolation(violationType);
    }

    function unauthorizedUseViolation(bool unauthorizedUsage) external {
        require(currentState == State.Active, "Not in Active state");
        require(unauthorizedUsage, "Unauthorized use not detected");

        violationDate = block.timestamp;
        violationDetails = "Unauthorized use of SOFTWARE or Source Code";
        isViolated = true;
        currentState = State.Violated;
        emit UnauthorizedUseViolation();
    }
}

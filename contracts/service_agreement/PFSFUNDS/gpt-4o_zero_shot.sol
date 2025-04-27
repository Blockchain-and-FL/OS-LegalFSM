// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract TrustAdviserFSM {

    struct Party {
        string name;
        bool signedAgreement;
    }

    Party public partyA;
    Party public partyB;
    address public regulatoryAgency;
    uint public executionDate;
    uint public endDate;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    bool public isManagementActive;
    string[] public auditRecords;
    string public violationDetails;
    uint public violationDate;
    bool public isRenewed;
    uint public renewPeriod;

    event AgreementSigned(address indexed party);
    event ManagementTerminated();
    event TerminationNotified();
    event AgreementTerminated();
    event AuditRequested(address indexed requester);
    event ErrorReported(string errorDetails);

    constructor() {
        partyA = Party("Trust", false);
        partyB = Party("Adviser", false);
        regulatoryAgency = address(0);
        executionDate = 1592956800; // 2020-06-24
        endDate = 0;
        terminationNoticeDate = 0;
        terminationDate = 0;
        isTerminated = false;
        isManagementActive = true;
    }

    modifier onlyEitherParty() {
        require(msg.sender == regulatoryAgency || msg.sender == address(partyA) || msg.sender == address(partyB), "Not authorized");
        _;
    }

    modifier onlyPartyAorRegulatory() {
        require(msg.sender == regulatoryAgency || msg.sender == address(partyA), "Not authorized");
        _;
    }

    function signAgreement() external onlyEitherParty {
        if (msg.sender == address(partyA)) {
            partyA.signedAgreement = true;
        } 
        if (msg.sender == address(partyB)) {
            partyB.signedAgreement = true;
        }

        emit AgreementSigned(msg.sender);

        if (partyA.signedAgreement && partyB.signedAgreement) {
            endDate = executionDate + (2 * 365 days);
        }
    }

    function managementTerminated() external {
        require(!isManagementActive, "Management is still active");
        isTerminated = true;
        terminationDate = block.timestamp;

        emit ManagementTerminated();
    }

    function notifyTermination() external onlyEitherParty {
        require(block.timestamp < endDate - 60 days, "Too late to notify termination");
        terminationNoticeDate = block.timestamp;

        emit TerminationNotified();
    }

    function terminateAgreement() external {
        require(terminationNoticeDate != 0 && block.timestamp < endDate, "Termination conditions not met");
        terminationDate = block.timestamp;
        isTerminated = true;

        emit AgreementTerminated();
    }

    function requestAudit() external onlyPartyAorRegulatory {
        emit AuditRequested(msg.sender);
    }

    function reportError(string calldata errorDetails) external {
        require(msg.sender == address(partyB), "Only Adviser can report errors");
        auditRecords.push(errorDetails);

        emit ErrorReported(errorDetails);
    }
}
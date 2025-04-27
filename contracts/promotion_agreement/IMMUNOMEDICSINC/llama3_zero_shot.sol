pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    uint private execDate;
    uint private endDate;
    uint private terminationDate;
    uint private violationDate;
    bool private competingProd;
    bool private competingApproval;
    bool private isAcquired;
    bool private salesReq;
    uint private minSales;
    uint private serviceFee;
    uint private auditNoticeDate;
    string private auditStatus;
    string private violationDetails;

    // Events
    event Signed(address party);
    event AgreementActive();
    event AgreementExpired();
    event AgreementViolated(string reason);
    event AgreementTerminated();
    event ServiceFeePaid(uint amount);
    event AuditPerformed();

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
        require(msg.sender == partyA || msg.sender == partyB, "Only either party A or B can perform this action");
        _;
    }

    // Constructor
    constructor(address _partyA, address _partyB, uint _execDate, uint _endDate) public {
        partyA = _partyA;
        partyB = _partyB;
        execDate = _execDate;
        endDate = _endDate;
        partyASigned = false;
        partyBSigned = false;
        auditStatus = "inactive";
    }

    // on draft state
    function signAgreement() public {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            if (block.timestamp >= execDate && block.timestamp <= endDate) {
                emit AgreementActive();
                // Transition to active state
            }
        }
    }

    // on active state
    function checkEffectivePeriod() public {
        if (block.timestamp > endDate) {
            emit AgreementExpired();
            // Transition to expired state
        }
    }

    function checkCompetingProducts(bool _competingApproval, bool _competingProd) public onlyPartyA {
        if (!_competingApproval && _competingProd) {
            violationDetails = "Marketing of competing product";
            violationDate = block.timestamp;
            emit AgreementViolated(violationDetails);
            // Transition to violated state
        }
    }

    function checkEmploymentRestriction(bool _employeeViolation) public onlyPartyB {
        if (_employeeViolation) {
            violationDetails = "Employment solicitation violation";
            violationDate = block.timestamp;
            emit AgreementViolated(violationDetails);
            // Transition to violated state
        }
    }

    function checkSafetyRecords(bool _safetyRecordsDestroyed) public onlyPartyB {
        if (_safetyRecordsDestroyed) {
            violationDetails = "Failure to notify before record destruction";
            violationDate = block.timestamp;
            emit AgreementViolated(violationDetails);
            // Transition to violated state
        }
    }

    function checkAcquisition(bool _isAcquired, bool _salesReq) public onlyEitherParty {
        if (_isAcquired && _salesReq) {
            terminationDate = block.timestamp;
            emit AgreementTerminated();
            // Transition to terminated state
        }
    }

    function checkServiceFee(uint _netSalesQuarterly, uint _baselineSales) public onlyPartyA {
        if (_netSalesQuarterly > _baselineSales) {
            serviceFee = _netSalesQuarterly - _baselineSales;
            payable(partyB).transfer(serviceFee);
            emit ServiceFeePaid(serviceFee);
        }
    }

    function checkSalesActivity(uint _salesAchieved, uint _minSalesRequired) public onlyPartyA {
        if (_salesAchieved < _minSalesRequired) {
            terminationDate = block.timestamp;
            emit AgreementTerminated();
            // Transition to terminated state
        }
    }

    function checkIPOwnership(bool _ipOwnershipClaimed) public onlyPartyB {
        if (_ipOwnershipClaimed) {
            violationDetails = "IP ownership violation";
            violationDate = block.timestamp;
            emit AgreementViolated(violationDetails);
            // Transition to violated state
        }
    }

    function performAudit(bool _auditRequest) public onlyPartyA {
        if (_auditRequest) {
            auditStatus = "completed";
            emit AuditPerformed();
        }
    }
}

pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    uint private executionDate;
    uint private effectivePeriod;
    uint private endDate;
    bool private isRenewed;
    uint private renewPeriod;
    uint private terminationNoticePeriod;
    uint private terminationNoticeDate;
    uint private terminationDate;
    bool private isTerminated;
    address private hostingParty;
    uint private lastAuditDate;

    // Events
    event SignAgreement(address indexed party);
    event NotifyTermination();
    event TerminateAgreement();
    event ContractRenewed();
    event RevenueDistribution(address indexed party, uint revenueShareA, uint revenueShareB, uint revenue);
    event ApproveMarkUsage(address indexed party, string purpose);
    event AuditRequest(address indexed party, bool auditRequest);
    event Violated();
    event Terminated();

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only party A can call this function");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only party B can call this function");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only either party A or party B can call this function");
        _;
    }

    // Constructor
    constructor() {
        partyA = address(uint160(uint256(keccak256("Dassault Systemes"))));
        partyB = address(uint160(uint256(keccak256("PlanetCAD"))));
        partyASigned = false;
        partyBSigned = false;
        executionDate = 946684800; // 2000-11-14
        effectivePeriod = 3 * 365 days;
        endDate = 0;
        isRenewed = false;
        renewPeriod = 12 * 30 days;
        terminationNoticePeriod = 180 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        isTerminated = false;
        hostingParty = partyA;
        lastAuditDate = 0;
    }

    // State transitions
    function signAgreement() public onlyEitherParty {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            endDate = executionDate + effectivePeriod;
        }
        emit SignAgreement(msg.sender);
    }

    function notifyTermination() public onlyEitherParty {
        require(block.timestamp < endDate - terminationNoticePeriod, "Termination notice period has passed");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public onlyEitherParty {
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Termination conditions not met");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit TerminateAgreement();
    }

    function contractRenewed() public onlyEitherParty {
        require(block.timestamp > endDate && !isTerminated, "Contract renewal conditions not met");
        executionDate = block.timestamp;
        isRenewed = true;
        emit ContractRenewed();
    }

    function revenueDistribution(address _hostingParty, uint _revenueShareForA, uint _revenueShareForB, uint _revenue) public onlyEitherParty {
        require(_hostingParty == partyA || _hostingParty == partyB, "Invalid hosting party");
        require(msg.sender == _hostingParty, "Only hosting party can call this function");
        // Update revenue shares
        // Transfer revenue to parties
        payable(partyA).transfer(_revenueShareForA * _revenue);
        payable(partyB).transfer(_revenueShareForB * _revenue);
        emit RevenueDistribution(_hostingParty, _revenueShareForA, _revenueShareForB, _revenue);
    }

    function approveMarkUsage(string memory _purpose) public onlyEitherParty {
        require(!isTerminated, "Contract is terminated");
        require(keccak256(abi.encodePacked(_purpose)) != keccak256(abi.encodePacked("Advertising")) &&
                keccak256(abi.encodePacked(_purpose)) != keccak256(abi.encodePacked("Marketing")) &&
                keccak256(abi.encodePacked(_purpose)) != keccak256(abi.encodePacked("Promotion")) &&
                keccak256(abi.encodePacked(_purpose)) != keccak256(abi.encodePacked("Sale")), "Invalid purpose");
        // Disapprove mark usage
        emit ApproveMarkUsage(msg.sender, _purpose);
    }

    function auditRequest(bool _auditRequest) public onlyEitherParty {
        require(_auditRequest, "Invalid audit request");
        require(block.timestamp > lastAuditDate + 365 days || lastAuditDate == 0, "Audit request period has not passed");
        lastAuditDate = block.timestamp;
        // Authorize audit
        emit AuditRequest(msg.sender, _auditRequest);
    }

    // State checks
    function isViolated() public view returns (bool) {
        return true; // Always true in this state
    }

    function isTerminated() public view returns (bool) {
        return isTerminated;
    }
}

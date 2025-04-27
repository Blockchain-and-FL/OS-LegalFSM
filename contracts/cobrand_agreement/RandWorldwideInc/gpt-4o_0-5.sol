// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {
    enum State { Draft, Active, Violated, Terminated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA = Party("Dassault Systemes", 0x123... /* Party A Wallet Address */, false);
    Party public partyB = Party("PlanetCAD", 0x456... /* Party B Wallet Address */, false);

    uint public executionDate = 973036800; // Timestamp for 2000-11-14
    uint public effectivePeriod = 3 * 365 days;
    uint public endDate;
    bool public isRenewed = false;
    uint public renewPeriod = 12 * 30 days;
    uint public terminationNoticePeriod = 180 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated = false;
    address public hostingParty = partyA.wallet;
    uint public lastAuditDate;

    event SignAgreement();
    event NotifyTermination();
    event TerminateAgreement();
    event ContractRenewed();
    event RevenueDistribution(uint revenueShareForA, uint revenueShareForB);
    event ApproveMarkUsage();
    event AuditRequest();
    event StateTransition(State from, State to);

    constructor() {
        currentState = State.Draft;
    }

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit SignAgreement();
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < endDate, "Termination period passed.");
        require(terminationNoticeDate != 0, "Termination notice not given.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function contractRenewed() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > endDate, "Renewal period not reached.");
        require(!isTerminated, "Contract already terminated.");
        executionDate = block.timestamp;
        isRenewed = true;
        emit ContractRenewed();
    }

    function revenueDistribution(address hostingParty, uint revenueShareForA, uint revenueShareForB, uint revenue) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require((hostingParty == partyA.wallet || hostingParty == partyB.wallet) && msg.sender == hostingParty, "Unauthorized hosting party.");
        uint revenueForA = revenueShareForA * revenue / 100;
        uint revenueForB = revenueShareForB * revenue / 100;
        payable(partyA.wallet).transfer(revenueForA);
        payable(partyB.wallet).transfer(revenueForB);
        emit RevenueDistribution(revenueShareForA, revenueShareForB);
    }

    function approveMarkUsage(string memory purpose) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(keccak256(abi.encodePacked(purpose)) != keccak256(abi.encodePacked("Advertising")) &&
                keccak256(abi.encodePacked(purpose)) != keccak256(abi.encodePacked("Marketing")) &&
                keccak256(abi.encodePacked(purpose)) != keccak256(abi.encodePacked("Promotion")) &&
                keccak256(abi.encodePacked(purpose)) != keccak256(abi.encodePacked("Sale")), "Purpose not allowed.");
        require(!isTerminated, "Contract is terminated.");
        currentState = State.Violated;
        emit ApproveMarkUsage();
        emit StateTransition(State.Active, State.Violated);
    }

    function auditRequest(bool auditRequest) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(auditRequest, "Audit request not approved.");
        require(block.timestamp > lastAuditDate + 365 days || lastAuditDate == 0, "Audit already conducted recently.");
        lastAuditDate = block.timestamp;
        emit AuditRequest();
    }
}

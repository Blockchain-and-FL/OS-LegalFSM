// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    struct Party {
        string name;
        bool signedAgreement;
    }

    Party public partyA;
    Party public partyB;

    uint public executionDate;
    uint public effectivePeriod = 3 * 365 days;
    uint public endDate;
    bool public isRenewed = false;
    uint public renewPeriod = 12 * 30 days;
    uint public terminationNoticePeriod = 180 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated = false;
    string public hostingParty;
    uint public lastAuditDate;

    enum State { Draft, Active, Violated, Terminated }
    State public currentState;

    event AgreementSigned();
    event TerminationNotified();
    event AgreementTerminated();
    event ContractRenewed();
    event RevenueDistributed(uint revenueShareForA, uint revenueShareForB);
    event MarkUsageDisapproved();
    event AuditAuthorized();

    constructor() {
        partyA = Party("Dassault Systemes", false);
        partyB = Party("PlanetCAD", false);
        executionDate = 973036800; // 2000-11-14
        hostingParty = partyA.name;
        currentState = State.Draft;
    }

    function signAgreement(string memory actor) public {
        require(currentState == State.Draft, "Agreement is not in draft state.");
        if (keccak256(abi.encodePacked(actor)) == keccak256(abi.encodePacked(partyA.name))) {
            partyA.signedAgreement = true;
        } else if (keccak256(abi.encodePacked(actor)) == keccak256(abi.encodePacked(partyB.name))) {
            partyB.signedAgreement = true;
        }
        
        if (partyA.signedAgreement && partyB.signedAgreement) {
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit AgreementSigned();
        }
    }

    function notifyTermination() public {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Cannot notify termination past the notice period.");
        terminationNoticeDate = block.timestamp;
        emit TerminationNotified();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Cannot terminate the agreement now.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit AgreementTerminated();
    }

    function contractRenewed() public {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp > endDate && !isTerminated, "Cannot renew the contract now.");
        executionDate = block.timestamp;
        isRenewed = true;
        emit ContractRenewed();
    }

    function revenueDistribution(
        string memory currentActor,
        string memory currentHostingParty,
        uint revenueShareForA,
        uint revenueShareForB,
        uint revenue
    ) public payable {
        require(currentState == State.Active, "Agreement is not active.");
        require(
            (keccak256(abi.encodePacked(hostingParty)) == keccak256(abi.encodePacked("PlanetCAD")) ||
            keccak256(abi.encodePacked(hostingParty)) == keccak256(abi.encodePacked("Dassault Systemes"))) &&
            keccak256(abi.encodePacked(currentActor)) == keccak256(abi.encodePacked(currentHostingParty)), 
            "Unauthorized hosting party."
        );
        uint partyAShare = revenue * revenueShareForA / 100;
        uint partyBShare = revenue * revenueShareForB / 100;
        payable(address(uint160(uint(keccak256(abi.encodePacked(partyA.name)))))).transfer(partyAShare);
        payable(address(uint160(uint(keccak256(abi.encodePacked(partyB.name)))))).transfer(partyBShare);
        emit RevenueDistributed(revenueShareForA, revenueShareForB);
    }

    function approveMarkUsage(string memory purpose) public {
        require(currentState == State.Active, "Agreement is not active.");
        require(!isTerminated, "Agreement is terminated.");
        
        if (keccak256(abi.encodePacked(purpose)) != keccak256(abi.encodePacked("Advertising")) &&
            keccak256(abi.encodePacked(purpose)) != keccak256(abi.encodePacked("Marketing")) &&
            keccak256(abi.encodePacked(purpose)) != keccak256(abi.encodePacked("Promotion")) &&
            keccak256(abi.encodePacked(purpose)) != keccak256(abi.encodePacked("Sale"))) {
            currentState = State.Violated;
            emit MarkUsageDisapproved();
        }
    }

    function auditRequest(bool auditRequested) public {
        require(currentState == State.Active, "Agreement is not active.");
        require(auditRequested && (block.timestamp > lastAuditDate + 365 days || lastAuditDate == 0), "Audit conditions not met.");
        
        lastAuditDate = block.timestamp;
        emit AuditAuthorized();
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint public executionDate;
    uint public effectivePeriod;
    uint public endDate;
    bool public isRenewed;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    Party public hostingParty;
    uint public lastAuditDate;

    event StateTransition(State from, State to);
    event sign_agreement();
    event notify_termination();
    event terminate_agreement();
    event contract_renewed();
    event revenue_distribution();
    event approve_mark_usage();
    event audit_request();

    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA = Party("Dassault Systemes", _partyAWallet, false);
        partyB = Party("PlanetCAD", _partyBWallet, false);
        executionDate = block.timestamp;
        effectivePeriod = 3 * 365 days;
        isRenewed = false;
        renewPeriod = 12 * 30 days;
        terminationNoticePeriod = 180 days;
        isTerminated = false;
        hostingParty = partyA;
        currentState = State.draft;
    }

    function transferTo(address payable _to, uint256 _amount) internal {
        require(address(this).balance >= _amount, "Insufficient balance.");
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        emit sign_agreement();

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Termination notice period passed.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate, "End date passed.");
        require(terminationNoticeDate != 0, "Termination notice not filed.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function contractRenewed() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate, "End date not reached.");
        require(isTerminated == false, "Contract is terminated.");

        executionDate = block.timestamp;
        isRenewed = true;
        emit contract_renewed();
    }

    function revenueDistribution(address payable hostingPartyAddress, uint revenueShareForA, uint revenueShareForB, uint revenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == hostingPartyAddress, "Invalid hosting party.");
        require((msg.sender == partyA.wallet && hostingPartyAddress == partyA.wallet) ||
                (msg.sender == partyB.wallet && hostingPartyAddress == partyB.wallet), "Unauthorized hosting party.");

        uint shareA = (revenue * revenueShareForA) / 100;
        uint shareB = (revenue * revenueShareForB) / 100;

        require(address(this).balance >= shareA + shareB, "Insufficient contract balance.");

        transferTo(payable(partyA.wallet),shareA);
        transferTo(payable(partyB.wallet),shareB);

        emit revenue_distribution();
    }

    function approveMarkUsage(string memory purpose) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(isTerminated == false, "Contract is terminated.");
        require(
            keccak256(abi.encodePacked(purpose)) != keccak256(abi.encodePacked("Advertising")) &&
            keccak256(abi.encodePacked(purpose)) != keccak256(abi.encodePacked("Marketing")) &&
            keccak256(abi.encodePacked(purpose)) != keccak256(abi.encodePacked("Promotion")) &&
            keccak256(abi.encodePacked(purpose)) != keccak256(abi.encodePacked("Sale")),
            "Purpose is not allowed."
        );

        currentState = State.violated;
        emit approve_mark_usage();
        emit StateTransition(State.active, State.violated);
    }

    function auditRequest(bool auditRequest) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(auditRequest == true, "Invalid audit request.");
        require(block.timestamp > lastAuditDate + 365 days || lastAuditDate == 0, "Audit request too frequent.");

        lastAuditDate = block.timestamp;
        emit audit_request();
    }
}
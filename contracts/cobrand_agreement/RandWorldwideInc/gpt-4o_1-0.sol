// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Violated, Terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA = Party("Dassault Systemes", payable(address(0xa)), false);
    Party public partyB = Party("PlanetCAD", payable(address(0xb)), false);

    uint256 public executionDate = 974822400; // Unix timestamp for 2000-11-14
    uint256 public effectivePeriod = 3 * 365 days;
    uint256 public renewPeriod = 12 * 30 days;
    uint256 public terminationNoticePeriod = 180 days;

    uint256 public endDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public lastAuditDate;

    bool public isRenewed = false;
    bool public isTerminated = false;

    Party public hostingParty = partyA;

    event SignAgreement();
    event NotifyTermination();
    event TerminateAgreement();
    event ContractRenewed();
    event RevenueDistribution();
    event ApproveMarkUsage();
    event AuditRequest();
    event StateTransition(State from, State to);

    modifier onlyParties() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized actor.");
        _;
    }

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public onlyParties {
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

    function notifyTermination() public onlyParties {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice period has passed.");

        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public onlyParties {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate, "End date has passed.");
        require(terminationNoticeDate != 0, "Termination notice not given.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function contractRenewed() public onlyParties {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > endDate, "End date not passed.");
        require(!isTerminated, "Contract is terminated.");

        executionDate = block.timestamp;
        isRenewed = true;
        
        emit ContractRenewed();
    }

    function revenueDistribution(address payable hostingParty, uint256 revenueShareForA, uint256 revenueShareForB, uint256 revenue) public onlyParties {
        require(currentState == State.Active, "Invalid state transition.");
        require((hostingParty == partyA.wallet || hostingParty == partyB.wallet) && msg.sender == hostingParty, "Invalid hosting party or actor.");

        uint256 revenueA = (revenue * revenueShareForA) / 100;
        uint256 revenueB = (revenue * revenueShareForB) / 100;

        partyA.wallet.transfer(revenueA);
        partyB.wallet.transfer(revenueB);
        
        emit RevenueDistribution();
    }

    function approveMarkUsage(string memory purpose) public onlyParties {
        require(currentState == State.Active, "Invalid state transition.");
        require(!(keccak256(abi.encodePacked(purpose)) == keccak256("Advertising") || 
                  keccak256(abi.encodePacked(purpose)) == keccak256("Marketing") || 
                  keccak256(abi.encodePacked(purpose)) == keccak256("Promotion") ||
                  keccak256(abi.encodePacked(purpose)) == keccak256("Sale")), "Purpose not allowed.");

        require(!isTerminated, "Contract is terminated.");

        currentState = State.Violated;
        emit ApproveMarkUsage();
        emit StateTransition(State.Active, State.Violated);
    }

    function auditRequest(bool auditRequest) public onlyParties {
        require(currentState == State.Active, "Invalid state transition.");
        require(auditRequest, "Audit request not approved.");
        require(block.timestamp > lastAuditDate + 365 days || lastAuditDate == 0, "Audit period not expired.");

        lastAuditDate = block.timestamp;
        
        emit AuditRequest();
    }
}

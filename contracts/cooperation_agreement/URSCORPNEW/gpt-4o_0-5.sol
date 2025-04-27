// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {
    enum State { Draft, Active, Violated, Terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public annualMeeting2025 = 1672444800; // 2015-12-31 in UNIX timestamp
    uint256 public cooperationPeriod;
    bool public materialBreach;
    uint256 public materialBreachNoticeDate;
    uint256 public materialBreachRemedyDeadline;
    bool public nonDisparagementActive = true;
    uint256 public terminationDate;
    bool public isTerminated;
    string public governingLaw = "Delaware";

    event SignAgreement();
    event BreachNonDisparagement();
    event RemedyMaterialBreach();
    event MaterialBreachUnremedied();
    event TerminateAgreement();
    event StateTransition(State from, State to);

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA = Party("JANA Partners LLC", _partyAWallet, false);
        partyB = Party("URS Corporation", _partyBWallet, false);
        currentState = State.Draft;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            cooperationPeriod = executionDate + annualMeeting2025 - 30 days;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

        emit SignAgreement();
    }

    function breachNonDisparagement(bool disparagingStatement) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(nonDisparagementActive, "Non-disparagement is not active.");
        require(disparagingStatement, "No disparaging statement provided.");

        materialBreach = true;
        materialBreachNoticeDate = block.timestamp;
        emit BreachNonDisparagement();
    }

    function remedyMaterialBreach() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= materialBreachNoticeDate + 3 days, "Remedy period passed.");

        materialBreach = false;
        emit RemedyMaterialBreach();
    }

    function materialBreachUnremedied() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > materialBreachRemedyDeadline, "Remedy deadline not passed.");
        require(materialBreach, "No material breach to remedy.");

        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        currentState = State.Violated;
        emit MaterialBreachUnremedied();
        emit StateTransition(State.Active, State.Violated);
    }

    function terminateAgreement() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < cooperationPeriod, "Cooperation period has ended.");
        require(!materialBreach, "Cannot terminate with active material breach.");

        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }
}
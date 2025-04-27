// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {
    enum State { Draft, Active, Violated, Terminated }
    State public currentState;

    struct Party {
        address wallet;
        bool signed;
    }
    
    Party public partyA;
    Party public partyB;

    uint public executionDate;
    uint public cooperationPeriod;
    bool public materialBreach;
    uint public materialBreachNoticeDate;
    uint public materialBreachRemedyDeadline;
    bool public nonDisparagementActive;
    uint public terminationDate;
    bool public isTerminated;

    event SignAgreement(address indexed actor);
    event StateTransition(State from, State to);
    event BreachNonDisparagement(address actor, string statement);
    event RemedyMaterialBreach(address actor);
    event MaterialBreachUnremedied();
    event TerminateAgreement(address actor);

    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party(_partyAWallet, false);
        partyB = Party(_partyBWallet, false);
        currentState = State.Draft;
        nonDisparagementActive = true;
        materialBreach = false;
        isTerminated = false;
    }

    modifier onlyInState(State state) {
        require(currentState == state, "Invalid state transition.");
        _;
    }

    function signAgreement() public onlyInState(State.Draft) {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            // Assuming annualMeeting2025 is set as a timestamp, assume it as a constant for the example
            uint256 annualMeeting2025 = 1735689600; // 2015-12-31
            cooperationPeriod = executionDate + (annualMeeting2025 - 30 days);
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

        emit SignAgreement(msg.sender);
    }

    function breachNonDisparagement(string memory disparagingStatement) public onlyInState(State.Active) {
        require(nonDisparagementActive, "Non-disparagement is not active.");
        require(bytes(disparagingStatement).length > 0, "Disparaging statement is required.");

        materialBreach = true;
        materialBreachNoticeDate = block.timestamp;
        emit BreachNonDisparagement(msg.sender, disparagingStatement);
    }

    function remedyMaterialBreach() public onlyInState(State.Active) {
        require(block.timestamp <= materialBreachNoticeDate + 3 days, "Remedy period ended.");
        
        materialBreach = false;
        emit RemedyMaterialBreach(msg.sender);
    }

    function materialBreachUnremedied() public onlyInState(State.Active) {
        require(block.timestamp > materialBreachRemedyDeadline, "Breach remedy deadline not passed.");
        require(materialBreach, "No material breach.");

        currentState = State.Violated;
        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;

        emit MaterialBreachUnremedied();
        emit StateTransition(State.Active, State.Violated);
    }

    function terminateAgreement() public onlyInState(State.Active) {
        require(block.timestamp <= cooperationPeriod, "Beyond cooperation period end.");
        require(!materialBreach, "Material breach exists.");

        currentState = State.Terminated;
        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;

        emit TerminateAgreement(msg.sender);
        emit StateTransition(State.Active, State.Terminated);
    }
}

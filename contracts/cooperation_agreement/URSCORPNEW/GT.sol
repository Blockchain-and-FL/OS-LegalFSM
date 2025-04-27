// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, violated, terminated }

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    uint256 public executionDate;
    uint256 public annualMeeting2025;
    uint256 public cooperationPeriod;
    bool public materialBreach;
    uint256 public materialBreachNoticeDate;
    uint256 public materialBreachRemedyDeadline;
    bool public nonDisparagementActive;
    uint256 public terminationDate;
    bool public isTerminated;
    string public governingLaw;
    State public currentState;


    constructor(address _partyAWallet, address _partyBWallet) {
        partyA.name = "JANA Partners LLC";
        partyB.name = "URS Corporation";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        annualMeeting2025 = 1451520000; //"2015-12-31"
        governingLaw = "Delaware";
        nonDisparagementActive = true;
        currentState = State.draft;  // Initial state
    }

    // Helper function to check if it's a business day (simplified for demonstration)
    function isBusinessDay(uint256 timestamp) internal pure returns (bool) {
        uint256 dayOfWeek = (timestamp / 1 days) % 7;  // Sunday is 0, ... Saturday is 6
        return dayOfWeek >= 1 && dayOfWeek <= 5; // Considering Monday to Friday as business days.
    }

    function addBusinessDays(uint256 timestamp, uint256 daysToAdd) internal pure returns (uint256) {
        uint256 count = 0;
        for (uint i = 0; count < daysToAdd; i++) {
            timestamp += 1 days;
            if (isBusinessDay(timestamp)) { count++;}
    }
       return timestamp;
    }


    event sign_agreement();
    event breach_non_disparagement();
    event StateTransition(State from, State to);
    event remedy_material_breach();
    event material_breach_unremedied();
    event terminate_agreement();

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            cooperationPeriod = executionDate + annualMeeting2025 - 30 days;
            currentState = State.active;
        }
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }


    function breachNonDisparagement(bool disparagingStatement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(nonDisparagementActive && disparagingStatement, "Condition not met.");

        materialBreach = true;
        materialBreachNoticeDate = block.timestamp;
        materialBreachRemedyDeadline = addBusinessDays(materialBreachNoticeDate,3); //add 3 Business days to breach notice date

        emit breach_non_disparagement();
    }



    function remedyMaterialBreach() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <=  materialBreachRemedyDeadline, "Remedy deadline passed.");

        materialBreach = false;
        emit remedy_material_breach();
    }


    function materialBreachUnremedied() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > materialBreachRemedyDeadline && materialBreach, "Condition not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        currentState = State.violated;

        emit material_breach_unremedied();
        emit StateTransition(State.active, State.violated);
    }



    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < cooperationPeriod && !materialBreach, "Condition not met for termination.");


        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }



}
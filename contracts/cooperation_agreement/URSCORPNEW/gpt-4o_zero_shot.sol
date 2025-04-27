// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    string public partyAName = "JANA Partners LLC";
    string public partyBName = "URS Corporation";
    bool public partyASigned = false;
    bool public partyBSigned = false;
    uint256 public executionDate;
    uint256 public cooperationPeriod;
    bool public materialBreach = false;
    uint256 public materialBreachNoticeDate;
    uint256 public materialBreachRemedyDeadline;
    bool public nonDisparagementActive = true;
    uint256 public terminationDate;
    bool public isTerminated = false;
    string public governingLaw = "Delaware";

    address public partyA;
    address public partyB;

    enum State { Draft, Active, Violated, Terminated }
    State public currentState;

    event AgreementSigned(address indexed party);
    event BreachNonDisparagement(address indexed party, string statement);
    event MaterialBreachRemedied();
    event AgreementTerminated();

    modifier onlyParties() {
        require(msg.sender == partyA || msg.sender == partyB, "Not authorized");
        _;
    }

    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        currentState = State.Draft;
    }

    function signAgreement() external onlyParties {
        require(currentState == State.Draft, "Only in Draft state");

        if (msg.sender == partyA) {
            partyASigned = true;
        }

        if (msg.sender == partyB) {
            partyBSigned = true;
        }

        emit AgreementSigned(msg.sender);

        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            // Let's assume 2015-12-31 is a constant value in seconds from epoch
            uint256 annualMeeting2025 = 1672444800;
            cooperationPeriod = executionDate + (annualMeeting2025 - 30 days);
            currentState = State.Active;
        }
    }

    function breachNonDisparagement(string calldata disparagingStatement) external onlyParties {
        require(currentState == State.Active, "Only in Active state");
        require(nonDisparagementActive, "Non-Disparagement is inactive");
        require(bytes(disparagingStatement).length > 0, "Disparaging statement required");

        materialBreach = true;
        materialBreachNoticeDate = block.timestamp;
        emit BreachNonDisparagement(msg.sender, disparagingStatement);
    }

    function remedyMaterialBreach() external onlyParties {
        require(currentState == State.Active, "Only in Active state");
        require(materialBreach, "No material breach");
        require(block.timestamp <= materialBreachNoticeDate + 3 days, "Outside remedy period");

        materialBreach = false;
        emit MaterialBreachRemedied();
    }

    function checkMaterialBreachUnremedied() external onlyParties {
        require(currentState == State.Active, "Only in Active state");
        require(block.timestamp > materialBreachRemedyDeadline, "Remedy deadline not reached");
        require(materialBreach, "Material breach has been remedied");

        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        currentState = State.Violated;
    }

    function terminateAgreement() external onlyParties {
        require(currentState == State.Active, "Only in Active state");
        require(block.timestamp < cooperationPeriod, "Cooperation period over");
        require(!materialBreach, "Material breach must be remedied first");

        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        currentState = State.Terminated;

        emit AgreementTerminated();
    }
}

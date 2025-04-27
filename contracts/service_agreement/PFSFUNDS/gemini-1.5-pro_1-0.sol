pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, terminated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    address public regulatoryAgency;

    uint256 public executionDate;
    uint256 public effectivePeriod;
    uint256 public endDate;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;

    bool public isTerminated;
    bool public isManagementActive;

    string[] public auditRecords;
    string public violationDetails;
    uint256 public violationDate;

    bool public isRenewed;
    uint256 public renewPeriod;


    event sign_agreement();
    event management_terminated();
    event notify_termination();
    event terminate_agreement();
    event request_audit();
    event report_error(string errorDetails);
    event StateTransition(State from, State to);


    constructor(address _partyA, address _partyB) {
        partyA.name = "Trust";
        partyB.name = "Adviser";
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
        executionDate = 1592976000; // "2020-06-24"
        effectivePeriod = 2 * 365 days;
        terminationNoticePeriod = 60 days;
        currentState = State.draft;
    }


    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function managementTerminated() public {
        require(currentState == State.active, "Invalid state transition.");
        require(!isManagementActive, "Management is still active.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit management_terminated();
        emit StateTransition(State.active, State.terminated);
    }


    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < endDate - terminationNoticePeriod,"Too late for notification.");

        terminationNoticeDate = block.timestamp; 
        emit notify_termination();
    }


    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0 && block.timestamp < endDate, "Invalid termination conditions.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }


    function requestAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == regulatoryAgency, "Unauthorized party.");
        // In a real scenario, access control logic would be implemented here
        // to grant access to auditRecords for the current actor.
        emit request_audit();

    }



    function reportError(string memory errorDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        auditRecords.push(errorDetails);
        emit report_error(errorDetails);  
    }



    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}
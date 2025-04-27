pragma solidity ^0.8.0;

contract Agreement {

    enum State { Draft, Active, Terminated }
    State public currentState;

    struct Party {
        string name;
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

    // Audit Records - Simplified for demonstration.  In a real scenario, this would likely be more complex
    string[] public auditRecords;

    string public violationDetails;
    uint256 public violationDate;
    bool public isRenewed;
    uint256 public renewPeriod;


    event StateChanged(State newState);
    event AgreementSigned(address indexed party);
    event TerminationNotified(address indexed party);
    event AuditRequested(address indexed requester);
    event ErrorReported(string errorDetails);



    constructor()  {
        partyA.name = "Trust";
        partyB.name = "Adviser";
        executionDate = block.timestamp; // or a provided timestamp representing 2020-06-24
        effectivePeriod = 2 * 365 days;
        terminationNoticePeriod = 60 days;
        isManagementActive = true;
        currentState = State.Draft;
    }


    // Transition: Draft -> Active
    function signAgreement() external {
        require(currentState == State.Draft, "Agreement not in Draft state");

        if (msg.sender == address(this) ){ // Simulating either party -  Requires adjustment for real world usage to identify the party
            partyA.signed = true;
            emit AgreementSigned(address(this));
         } else {
            partyB.signed = true;
            emit AgreementSigned(msg.sender);
        }

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit StateChanged(currentState);
        }
    }

    // Transition: Active -> Terminated (Management Termination)
    function managementTerminated() external {
        require(currentState == State.Active, "Agreement not in Active state");
        require(!isManagementActive, "Management is still active");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit StateChanged(currentState);
    }

    // Transition: Active -> Active (Notify Termination)
    function notifyTermination() external {
        require(currentState == State.Active, "Agreement not in Active state");
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late to notify termination");

        terminationNoticeDate = block.timestamp;
        emit TerminationNotified(msg.sender); // Log which party notified
    }

    // Transition: Active -> Terminated (Terminate Agreement)
    function terminateAgreement() external {
        require(currentState == State.Active, "Agreement not in Active state");
        require(terminationNoticeDate != 0, "Termination not notified");
        require(block.timestamp < endDate, "Agreement already ended");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateChanged(currentState);
    }


    // Transition: Active -> Active (Request Audit)
    function requestAudit() external {
        require(currentState == State.Active, "Agreement not in Active state");
       require(msg.sender == address(this) || msg.sender == regulatoryAgency, "Not authorized to request audit");//Using address this in order to simulate party A or regulatory agency

        emit AuditRequested(msg.sender);
        // In a real implementation, access control logic would be applied here
    }

    // Transition: Active -> Active (Report Error)
    function reportError(string calldata errorDetails) external { 
        require(currentState == State.Active, "Agreement not in Active state");
        require(msg.sender == address(this), "Not authorized to report error");//Using address this in order to simulate party B


        auditRecords.push(errorDetails); //  Simplified audit record
        emit ErrorReported(errorDetails);
    }

     function setRegulatoryAgency(address _regulatoryAgency) external { //Helper addition for setting Regulatory Agency Address
       regulatoryAgency = _regulatoryAgency;
     }




}
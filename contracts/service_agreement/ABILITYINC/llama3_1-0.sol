pragma solidity ^0.8.0;

contract AgreementContract {
    enum State { draft, active, terminated, violated }
    State public currentState;

    address public providerWallet;
    address public recipientWallet;
    string public providerName;
    string public recipientName;
    bool public providerSigned;
    bool public recipientSigned;
    uint public effectiveDate;
    uint public terminationDate;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    bool public isTerminated;
    string public ipRights;
    bool public transferStatus;
    string public violationDetails;
    bool public writtenApproval;

    event sign_agreement(address indexed party);
    event notify_termination();
    event terminate_agreement();
    event transfer_ip_rights();
    event request_transfer(bool writtenApproval);
    event transfer_contract();
    event brand_infringement_violate(string violationDetails);
    event StateTransition(State previous, State next);

    constructor() {
        providerName = "TELCOSTAR PTE, LTD.";
        recipientName = "Ability Computer & Software Industries Ltd";
        terminationDate = 1609459200; // 2020-12-31
        terminationNoticePeriod = 7776000; // 90 days
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == providerWallet) {
            providerSigned = true;
        } else if (msg.sender == recipientWallet) {
            recipientSigned = true;
        }
        if (providerSigned && recipientSigned) {
            effectiveDate = block.timestamp;
        }
        currentState = State.active;
        emit sign_agreement(msg.sender);
        emit StateTransition(State.draft, State.active);
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= terminationDate - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= terminationDate && terminationNoticeDate != 0, "Termination date passed.");
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function transferIpRights() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == providerWallet, "Unauthorized party.");
        ipRights = recipientName;
        emit transfer_ip_rights();
    }

    function requestTransfer(bool writtenApproval_) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == recipientWallet, "Unauthorized party.");
        writtenApproval = writtenApproval_;
        emit request_transfer(writtenApproval_);
    }

    function transferContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == providerWallet, "Unauthorized party.");
        require(!transferStatus && writtenApproval, "Invalid transfer status.");
        transferStatus = true;
        emit transfer_contract();
    }

    function brandInfringementViolate(bool brandInfringement_) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(brandInfringement_, "Brand infringement not detected.");
        violationDetails = "Brand infringement after termination";
        currentState = State.violated;
        emit brand_infringement_violate(violationDetails);
        emit StateTransition(State.terminated, State.violated);
    }
}

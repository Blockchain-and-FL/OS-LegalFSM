pragma solidity ^0.8.0;

contract Agreement {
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
    bool public brandInfringement;

    event sign_agreement();
    event notify_termination();
    event terminate_agreement();
    event transfer_ip_rights();
    event request_transfer(bool writtenApproval);
    event transfer_contract();
    event brand_infringement_violate(string violationDetails);
    event StateTransition(State from, State to);

    constructor() {
        currentState = State.draft;
        providerName = "TELCOSTAR PTE, LTD.";
        recipientName = "Ability Computer & Software Industries Ltd";
        terminationDate = 1609459200; // 2020-12-31
        terminationNoticePeriod = 90 days;
        providerWallet = msg.sender;
        recipientWallet = msg.sender; // assume same wallet for simplicity
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == providerWallet || msg.sender == recipientWallet, "Unauthorized party.");
        if (msg.sender == providerWallet) {
            providerSigned = true;
        } else {
            recipientSigned = true;
        }
        if (providerSigned && recipientSigned) {
            effectiveDate = block.timestamp;
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == providerWallet || msg.sender == recipientWallet, "Unauthorized party.");
        require(block.timestamp <= terminationDate - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == providerWallet || msg.sender == recipientWallet, "Unauthorized party.");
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
        require(!transferStatus && writtenApproval, "Invalid transfer status or approval.");
        transferStatus = true;
        emit transfer_contract();
    }

    function brandInfringementViolate(bool brandInfringement_) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == providerWallet || msg.sender == recipientWallet, "Unauthorized party.");
        require(brandInfringement_, "Brand infringement not detected.");
        violationDetails = "Brand infringement after termination";
        currentState = State.violated;
        emit brand_infringement_violate(violationDetails);
        emit StateTransition(State.terminated, State.violated);
    }
}

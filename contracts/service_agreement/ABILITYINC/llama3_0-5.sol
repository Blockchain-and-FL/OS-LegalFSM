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

    event sign_agreement(address indexed actor);
    event notify_termination();
    event terminate_agreement();
    event transfer_ip_rights();
    event request_transfer();
    event transfer_contract();
    event brand_infringement_violate();
    event StateTransition(State indexed from, State indexed to);

    constructor() {
        providerName = "TELCOSTAR PTE, LTD.";
        recipientName = "Ability Computer & Software Industries Ltd";
        terminationDate = 1609459200; // 2020-12-31
        terminationNoticePeriod = 90 days;
        currentState = State.draft;
        providerWallet = msg.sender; // set provider wallet to contract deployer
        recipientWallet = msg.sender; // set recipient wallet to contract deployer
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
        emit sign_agreement(msg.sender);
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

    function requestTransfer(bool writtenApprovalResult) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == recipientWallet, "Unauthorized party.");
        writtenApproval = writtenApprovalResult;
    }

    function transferContract(bool writtenApprovalResult) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == providerWallet, "Unauthorized party.");
        require(!transferStatus && writtenApprovalResult, "Invalid transfer status or approval.");
        transferStatus = true;
        emit transfer_contract();
    }

    function brandInfringementViolate(bool brandInfringementResult) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == providerWallet || msg.sender == recipientWallet, "Unauthorized party.");
        require(brandInfringementResult, "Brand infringement not detected.");
        violationDetails = "Brand infringement after termination";
        currentState = State.violated;
        emit brand_infringement_violate();
        emit StateTransition(State.terminated, State.violated);
    }
}

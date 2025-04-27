pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
    }

    Party public provider;
    Party public recipient;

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
    bool private writtenApproval; // Internal state variable


    event StateTransition(State from, State to);
    event sign_agreement();
    event notify_termination();
    event terminate_agreement();
    event transfer_ip_rights();
    event request_transfer();
    event transfer_contract();
    event brand_infringement_violate();


    constructor(address providerWallet, address recipientWallet) {
        provider.name = "TELCOSTAR PTE, LTD.";
        provider.wallet = providerWallet;
        recipient.name = "Ability Computer & Software Industries Ltd";
        recipient.wallet = recipientWallet;
        terminationDate = 1609372800; // "2020-12-31"
        terminationNoticePeriod = 90 days;
        ipRights = recipient.name;
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == provider.wallet || msg.sender == recipient.wallet, "Unauthorized party.");

        if (msg.sender == provider.wallet) {
            providerSigned = true;
        } else {
            recipientSigned = true;
        }

        if (providerSigned && recipientSigned) {
            effectiveDate = block.timestamp;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == provider.wallet || msg.sender == recipient.wallet, "Unauthorized party.");
        require(block.timestamp <= terminationDate - terminationNoticePeriod, "Too late for termination notice.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not given.");
        require(block.timestamp <= terminationDate, "Termination date passed.");

        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function transferIpRights() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == provider.wallet, "Unauthorized party.");

        ipRights = recipient.name;
        emit transfer_ip_rights();
    }

    function requestTransfer(bool _writtenApproval) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == recipient.wallet, "Unauthorized party.");

        writtenApproval = _writtenApproval;// Store the written approval internally
        emit request_transfer();
    }


    function transferContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == provider.wallet, "Unauthorized party.");
        require(!transferStatus, "Contract already transferred.");
        require(writtenApproval, "Written approval required."); //Check the internal state

        transferStatus = true;
        emit transfer_contract();
    }


    function brandInfringementViolate(bool brandInfringement) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == provider.wallet || msg.sender == recipient.wallet, "Unauthorized party.");
        require(brandInfringement, "No brand infringement reported.");

        violationDetails = "Brand infringement after termination";
        currentState = State.violated;
        emit brand_infringement_violate();
         emit StateTransition(State.terminated, State.violated);
    }


    function safeTransfer(address payable _to, uint256 _amount) internal { 
         (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

}
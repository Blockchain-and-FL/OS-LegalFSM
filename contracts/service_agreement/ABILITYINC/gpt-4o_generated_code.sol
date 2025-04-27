// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Agreement {
    enum State { Draft, Active, Terminated, Violated }

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party provider = Party("TELCOSTAR PTE, LTD.", 0x5B38Da6a701c568545dCfcB03FcB875f56beddC4, false);
    Party recipient = Party("Ability Computer & Software Industries Ltd", 0x5B38Da6a701c568545dCfcB03FcB875f56beddC4, false);

    State public currentState = State.Draft;
    uint public effectiveDate;
    uint public terminationDate = 1609372800; // 2020-12-31
    uint public terminationNoticePeriod = 90 days;
    uint public terminationNoticeDate;
    bool public isTerminated = false;
    string public ipRights = recipient.name;
    bool public transferStatus = false;
    string public violationDetails;

    event SignAgreement(address indexed actor);
    event NotifyTermination(address indexed actor);
    event TerminateAgreement();
    event TransferIpRights();
    event RequestTransfer();
    event TransferContract();
    event BrandInfringementViolate();
    event StateTransition(State from, State to);

    modifier onlyProvider() {
        require(msg.sender == provider.wallet, "Unauthorized: Not Provider");
        _;
    }

    modifier onlyRecipient() {
        require(msg.sender == recipient.wallet, "Unauthorized: Not Recipient");
        _;
    }

    function signAgreement() public {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == provider.wallet) {
            provider.signed = true;
        }
        if (msg.sender == recipient.wallet) {
            recipient.signed = true;
        }
        if (provider.signed && recipient.signed) {
            effectiveDate = block.timestamp;
            currentState = State.Active;
            emit SignAgreement(msg.sender);
            emit StateTransition(State.Draft, State.Active);
        } else {
            emit SignAgreement(msg.sender);
        }
    }

    function notifyTermination() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= terminationDate - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination(msg.sender);
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= terminationDate, "Termination date passed.");
        require(terminationNoticeDate != 0, "Termination notice not given.");
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function transferIpRights() public onlyProvider {
        require(currentState == State.Active, "Invalid state transition.");
        ipRights = recipient.name;
        emit TransferIpRights();
    }

    function requestTransfer() public onlyRecipient {
        require(currentState == State.Active, "Invalid state transition.");
        emit RequestTransfer();
    }

    function transferContract(bool writtenApproval) public onlyProvider {
        require(currentState == State.Active, "Invalid state transition.");
        require(!transferStatus, "Transfer already completed.");
        require(writtenApproval, "Written approval required.");
        transferStatus = true;
        emit TransferContract();
    }

    function brandInfringementViolate(bool brandInfringement) public {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(brandInfringement, "No brand infringement.");
        violationDetails = "Brand infringement after termination";
        currentState = State.Violated;
        emit BrandInfringementViolate();
        emit StateTransition(State.Terminated, State.Violated);
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        address wallet;
        bool signed;
    }

    Party public provider;
    Party public recipient;

    string public providerName = "TELCOSTAR PTE, LTD.";
    string public recipientName = "Ability Computer & Software Industries Ltd";
    uint256 public effectiveDate;
    uint256 public terminationDate = 1609372800; // 2020-12-31
    uint256 public terminationNoticePeriod = 90 days;
    uint256 public terminationNoticeDate;
    bool public isTerminated;
    string public ipRights = recipientName;
    bool public transferStatus;

    event SignAgreement();
    event NotifyTermination();
    event TerminateAgreement();
    event TransferIPRights();
    event RequestTransfer();
    event TransferContract();
    event BrandInfringementViolate();
    event StateTransition(State from, State to);

    modifier onlyProvider() {
        require(msg.sender == provider.wallet, "Unauthorized: Only provider");
        _;
    }

    modifier onlyRecipient() {
        require(msg.sender == recipient.wallet, "Unauthorized: Only recipient");
        _;
    }

    constructor(address _providerWallet, address _recipientWallet) {
        provider = Party(_providerWallet, false);
        recipient = Party(_recipientWallet, false);
        currentState = State.Draft;
    }

    function signAgreement() public {
        require(currentState == State.Draft, "Invalid state transition.");

        if (msg.sender == provider.wallet) {
            provider.signed = true;
        } else if (msg.sender == recipient.wallet) {
            recipient.signed = true;
        } else {
            revert("Unauthorized party.");
        }

        if (provider.signed && recipient.signed) {
            effectiveDate = block.timestamp;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

        emit SignAgreement();
    }

    function notifyTermination() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= terminationDate - terminationNoticePeriod, "Termination notice period passed.");

        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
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

    function transferIPRights() public onlyProvider {
        require(currentState == State.Active, "Invalid state transition.");

        ipRights = recipientName;
        emit TransferIPRights();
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
        require(brandInfringement, "Brand infringement not detected.");

        currentState = State.Violated;
        emit BrandInfringementViolate();
        emit StateTransition(State.Terminated, State.Violated);
    }
}
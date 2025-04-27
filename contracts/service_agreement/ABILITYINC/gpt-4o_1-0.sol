// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated, Violated }
    
    State public currentState;
    
    struct Party {
        string name;
        address wallet;
        bool signed;
    }
    
    Party public provider;
    Party public recipient;
    
    uint256 public effectiveDate;
    uint256 public terminationDate = 1609372800; // "2020-12-31" in Unix timestamp
    uint256 public terminationNoticeDate;
    uint256 public terminationNoticePeriod = 90 days;
    bool public isTerminated;
    string public ipRights;
    bool public transferStatus;
    string public violationDetails;

    event SignAgreement();
    event NotifyTermination();
    event TerminateAgreement();
    event TransferIpRights();
    event RequestTransfer();
    event TransferContract();
    event BrandInfringementViolate();
    event StateTransition(State from, State to);

    modifier onlyCurrentState(State requiredState) {
        require(currentState == requiredState, "Invalid state transition.");
        _;
    }

    constructor(address providerWallet, address recipientWallet) {
        provider = Party("TELCOSTAR PTE, LTD.", providerWallet, false);
        recipient = Party("Ability Computer & Software Industries Ltd", recipientWallet, false);
        ipRights = recipient.name;
        currentState = State.Draft;
    }

    function signAgreement() public onlyCurrentState(State.Draft) {
        require(
            msg.sender == provider.wallet || msg.sender == recipient.wallet, 
            "Unauthorized party."
        );

        if (msg.sender == provider.wallet) {
            provider.signed = true;
        }

        if (msg.sender == recipient.wallet) {
            recipient.signed = true;
        }

        if (provider.signed && recipient.signed) {
            effectiveDate = block.timestamp;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        
        emit SignAgreement();
    }

    function notifyTermination() public onlyCurrentState(State.Active) {
        require(
            msg.sender == provider.wallet || msg.sender == recipient.wallet, 
            "Unauthorized party."
        );
        require(
            block.timestamp <= (terminationDate - terminationNoticePeriod), 
            "Termination period has passed."
        );

        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public onlyCurrentState(State.Active) {
        require(
            block.timestamp < terminationDate, 
            "Termination date has passed."
        );
        require(
            terminationNoticeDate != 0, 
            "Terminated without notice."
        );

        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function transferIpRights() public onlyCurrentState(State.Active) {
        require(msg.sender == provider.wallet, "Only the provider can transfer IP rights.");

        ipRights = recipient.name;
        emit TransferIpRights();
    }

    function requestTransfer(bool writtenApproval) public onlyCurrentState(State.Active) {
        require(msg.sender == recipient.wallet, "Only the recipient can request transfer.");
        
        require(!transferStatus && writtenApproval, "Transfer conditions not met.");

        emit RequestTransfer();
    }

    function transferContract(bool writtenApproval) public onlyCurrentState(State.Active) {
        require(msg.sender == provider.wallet, "Only the provider can transfer contract.");
        require(!transferStatus && writtenApproval, "Transfer conditions not met.");

        transferStatus = true;
        emit TransferContract();
    }

    function brandInfringementViolate(bool brandInfringement) public onlyCurrentState(State.Terminated) {
        require(
            msg.sender == provider.wallet || msg.sender == recipient.wallet,
            "Unauthorized party."
        );
        require(brandInfringement, "No brand infringement detected.");

        violationDetails = "Brand infringement after termination";
        currentState = State.Violated;
        
        emit BrandInfringementViolate();
        emit StateTransition(State.Terminated, State.Violated);
    }
}
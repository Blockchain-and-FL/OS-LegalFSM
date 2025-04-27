// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { Draft, Active, Terminated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA = Party("HOVIONE INTER AG", 0x123... /* address */, false);
    Party public partyB = Party("INTERSECT ENT, Inc.", 0x456... /* address */, false);

    uint public executionDate = 1579478400; // 2020-01-20
    uint public effectivePeriod = 5 * 365 days;
    uint public terminationNoticePeriod = 60 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated = false;
    bool public buyoutStatus = false;
    uint public buyoutAmount = 50000;
    bool public productInspectionStatus = false;
    uint public nonConformityNoticeDate;
    uint public nonConformityFoundDate;
    string public nonConformityDetails;
    uint public endDate;
    bool public isRenewed = false;
    bool public productReturnStatus = false;

    event SignAgreement();
    event StateTransition(State from, State to);
    event ContractRenewalCheck();
    event TerminateAgreement();
    event NonConformingProductFound();
    event NonConformingProductNoticed();
    event NoObjectionFromCounterparty();
    event NotifyTermination();

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit SignAgreement();
    }

    function contractRenewalCheck() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated, "Cannot renew contract.");
        isRenewed = true;
        endDate += effectivePeriod; // Assuming renewPeriod is same as effectivePeriod
        emit ContractRenewalCheck();
    }

    function terminateAgreement(bool _buyoutStatus, uint _buyoutAmount) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(_buyoutStatus, "Buyout status is false.");
        buyoutStatus = _buyoutStatus;
        buyoutAmount = _buyoutAmount;
        terminationDate = block.timestamp;
        safeTransfer(payable(msg.sender == partyA.wallet ? partyB.wallet : partyA.wallet), buyoutAmount);
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function nonConformingProductFound(bool _productInspectionStatus) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(_productInspectionStatus, "Product inspection status is false.");
        productInspectionStatus = _productInspectionStatus;
        nonConformityFoundDate = block.timestamp;
        nonConformityDetails = "Product doesn't meet specifications";
        emit NonConformingProductFound();
    }

    function nonConformingProductNoticed() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(nonConformityFoundDate != 0 && block.timestamp <= nonConformityFoundDate + 30 days, "Notice period expired.");
        nonConformityNoticeDate = block.timestamp;
        emit NonConformingProductNoticed();
    }

    function noObjectionFromCounterparty() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp > nonConformityNoticeDate + 20 days, "Objection period not passed.");
        productReturnStatus = true;
        emit NoObjectionFromCounterparty();
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreementWithoutBuyout() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Cannot terminate without notice.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        require(address(this).balance >= amount, "Insufficient balance.");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }

    receive() external payable {}
}
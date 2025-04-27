// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA = Party("HOVIONE INTER AG", payable(0x5B38Da6a701c568545dCfcB03FcB875f56beddC4),false); // Specify actual address
    Party public partyB = Party("INTERSECT ENT, Inc.", payable(0x5B38Da6a701c568545dCfcB03FcB875f56beddC4),false); // Specify actual address

    uint256 public executionDate = 1579478400; // 2020-01-20 in Unix timestamp
    uint256 public effectivePeriod = 5 * 365 days;
    uint256 public endDate = executionDate + effectivePeriod;
    uint256 public terminationNoticePeriod = 60 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated = false;
    bool public buyoutStatus = false;
    uint256 public buyoutAmount = 50000 ether;
    bool public productInspectionStatus = false;
    uint256 public nonConformityFoundDate;
    string public nonConformityDetails;
    uint256 public nonConformityNoticeDate;
    bool public productReturnStatus;
    bool public isRenewed;

    modifier onlyState(State expectedState) {
        require(currentState == expectedState, "Invalid state transition.");
        _;
    }

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    event SignAgreement();
    event ContractRenewalCheck();
    event TerminateAgreement();
    event NonConformingProductFound();
    event NonConformingProductNoticed();
    event NoObjectionFromCounterparty();
    event NotifyTermination();
    event StateTransition(State indexed from, State indexed to);

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public onlyState(State.Draft) onlyParty {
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

    function contractRenewalCheck() public onlyState(State.Active) onlyParty {
        require(block.timestamp > endDate && !isTerminated, "Cannot renew contract.");

        isRenewed = true;
        endDate = endDate + 365 days; // Assuming renewPeriod is 365 days
        emit ContractRenewalCheck();
    }

    function terminateAgreementBuyout(bool _buyoutStatus, uint256 _buyoutAmount) public onlyState(State.Active) onlyParty {
        require(_buyoutStatus, "Buyout status must be true.");

        buyoutAmount = _buyoutAmount;
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;

        (msg.sender == partyA.wallet ? partyB.wallet : partyA.wallet).transfer(buyoutAmount);

        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function nonConformingProductFound(bool _productInspectionStatus) public onlyState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(_productInspectionStatus, "Product inspection not passed.");

        nonConformityFoundDate = block.timestamp;
        nonConformityDetails = "Product doesn't meet specifications";

        emit NonConformingProductFound();
    }

    function nonConformingProductNoticed() public onlyState(State.Active) {
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(nonConformityFoundDate != 0 && block.timestamp <= nonConformityFoundDate + 30 days, "Non-conformity notice period passed.");

        nonConformityNoticeDate = block.timestamp;

        emit NonConformingProductNoticed();
    }

    function noObjectionFromCounterparty() public onlyState(State.Active) {
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp > nonConformityNoticeDate + 20 days, "Objection period not met.");

        productReturnStatus = true;

        emit NoObjectionFromCounterparty();
    }

    function notifyTermination() public onlyState(State.Active) onlyParty {
        require(block.timestamp < endDate - terminationNoticePeriod, "Notification period passed.");

        terminationNoticeDate = block.timestamp;

        emit NotifyTermination();
    }

    function terminateAgreementNotice() public onlyState(State.Active) onlyParty {
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Termination condition not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;

        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }
}
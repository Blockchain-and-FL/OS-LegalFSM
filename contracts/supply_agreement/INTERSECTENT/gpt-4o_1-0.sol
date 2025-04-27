// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AgreementFSM {

    // Events
    event StateTransition(string fromState, string toState);
    event sign_agreement();
    event contract_renewal_check();
    event terminate_agreement();
    event non_conforming_product_found();
    event non_conforming_product_noticed();
    event no_objection_from_counterparty();
    event notify_termination();

    // States
    enum State { draft, active, terminated }
    State public currentState;

    // Participants
    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    // Contract dates and flags
    uint public executionDate;
    uint public endDate;
    uint public effectivePeriod = 5 * 365 days;
    uint public terminationNoticePeriod = 60 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated = false;
    bool public buyoutStatus = false;
    uint public buyoutAmount = 50000;
    bool public productInspectionStatus = false;
    uint public nonConformityFoundDate;
    string public nonConformityDetails;
    uint public nonConformityNoticeDate;
    bool public productReturnStatus = false;
    bool public isRenewed = false;

    // Constructor
    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party("HOVIONE INTER AG", _partyAWallet, false);
        partyB = Party("INTERSECT ENT, Inc.", _partyBWallet, false);
        executionDate = block.timestamp; // Assuming contract is deployed on the execution date for simplicity
        currentState = State.draft;
    }

    // Modifier to ensure only the specified party can call a function
    modifier onlyParty(address actor) {
        require(msg.sender == actor, "Unauthorized party.");
        _;
    }

    // Draft State - Sign Agreement
    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        }
        if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit sign_agreement();
            emit StateTransition("draft", "active");
        }
    }

    // Active State - Contract Renewal Check
    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate && isTerminated == false, "Renewal condition not met.");
        isRenewed = true;
        endDate += effectivePeriod; // Assuming renew period is the same as an effective period
        emit contract_renewal_check();
    }

    // Active State - Terminate Agreement with Buyout
    function terminateAgreementWithBuyout(bool _buyoutStatus) public {
        require(currentState == State.active, "Invalid state transition.");
        require(_buyoutStatus == true, "Buyout status is false.");
        buyoutStatus = _buyoutStatus;
        terminationDate = block.timestamp;
        require(address(this).balance >= buyoutAmount, "Insufficient contract balance.");
        payable(msg.sender == partyA.wallet ? partyB.wallet : partyA.wallet).transfer(buyoutAmount);
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition("active", "terminated");
    }

    // Active State - Non-Conforming Product Found
    function nonConformingProductFound(bool _productInspectionStatus) public onlyParty(partyB.wallet) {
        require(currentState == State.active, "Invalid state transition.");
        require(_productInspectionStatus == true, "Product inspection status is false.");
        productInspectionStatus = _productInspectionStatus;
        nonConformityFoundDate = block.timestamp;
        nonConformityDetails = "Product doesn't meet specifications";
        emit non_conforming_product_found();
    }

    // Active State - Non-Conforming Product Noticed
    function nonConformingProductNoticed() public onlyParty(partyB.wallet) {
        require(currentState == State.active, "Invalid state transition.");
        require(nonConformityFoundDate != 0, "Non-conformity not found.");
        require(block.timestamp <= nonConformityFoundDate + 30 days, "Notice period expired.");
        nonConformityNoticeDate = block.timestamp;
        emit non_conforming_product_noticed();
    }

    // Active State - No Objection from Counterparty
    function noObjectionFromCounterparty() public onlyParty(partyA.wallet) {
        require(currentState == State.active, "Invalid state transition.");
        require(nonConformityNoticeDate != 0, "No notice of non-conformity.");
        require(block.timestamp > nonConformityNoticeDate + 20 days, "Objection period not passed.");
        productReturnStatus = true;
        emit no_objection_from_counterparty();
    }

    // Active State - Notify Termination
    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice period expired.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    // Active State - Terminate Agreement Regular
    function terminateAgreementRegular() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate, "Agreement duration has passed.");
        require(terminationNoticeDate != 0, "Termination notice not given.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition("active", "terminated");
    }

    // Fallback function to receive ether
    receive() external payable {}
}

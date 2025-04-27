// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public effectivePeriod;
    uint256 public endDate;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public buyoutStatus;
    uint256 public buyoutAmount;
    bool public productInspectionStatus;
    uint256 public nonConformityFoundDate; // Renamed for clarity
    uint256 public nonConformityNoticeDate;
    string public nonConformityDetails;
    bool public isRenewed; // Added for renewal functionality
    uint256 public renewPeriod = 365 days; // Example renewal period, can be customized

    bool public productReturnStatus; //

    event StateTransition(State from, State to);
    event sign_agreement();
    event contract_renewal_check();
    event terminate_agreement();
    event non_conforming_product_found();
    event non_conforming_product_noticed();
    event no_objection_from_counterparty();
    event notify_termination();
    event make_payment();


    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyB.wallet = _partyBWallet;
        partyA = Party("HOVIONE INTER AG", _partyAWallet,false); // Specify actual address
        partyB = Party("INTERSECT ENT, Inc.",_partyBWallet,false); // Specify actual address

        executionDate = 1579507200;
        effectivePeriod = 5 * 365 days;
        terminationNoticePeriod = 60 days;
        buyoutAmount = 50000;

        currentState = State.draft; // Initial state
    }


    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        } else {
            revert("Unauthorized party.");
        }

        emit sign_agreement();


        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met.");

        isRenewed = true;
        endDate = endDate + renewPeriod; // Extend end date
        emit contract_renewal_check();
    }

    function terminateAgreement(bool _buyoutStatus, uint256 _buyoutAmount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(_buyoutStatus == true, "Buyout status is not true");


        terminationDate = block.timestamp;
        buyoutAmount = _buyoutAmount;
        safeTransfer(msg.sender == partyA.wallet ? payable(partyB.wallet) : payable(partyA.wallet), buyoutAmount);
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function nonConformingProductFound(bool _productInspectionStatus) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(_productInspectionStatus == true, "Product Inspection status is false.");

        nonConformityFoundDate = block.timestamp;
        nonConformityDetails = "Product doesn't meet specifications";
        emit non_conforming_product_found();
    }

    function nonConformingProductNoticed() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(nonConformityFoundDate != 0 && block.timestamp <= nonConformityFoundDate + 30 days, "Notice period passed.");

        nonConformityNoticeDate = block.timestamp;
        emit non_conforming_product_noticed();
    }


    function noObjectionFromCounterparty() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(nonConformityNoticeDate != 0 && block.timestamp > nonConformityNoticeDate + 20 days, "Objection period not over yet");

        productReturnStatus = true;
        emit no_objection_from_counterparty();

    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Too late to notify termination.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement2() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate && terminationNoticeDate!=0, "Termination conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }



    function safeTransfer(address payable _to, uint256 _value) internal {
        (bool success, ) = _to.call{value: _value}("");
        require(success, "Transfer failed.");
    }
}
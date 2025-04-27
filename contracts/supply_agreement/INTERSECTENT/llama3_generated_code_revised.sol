pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated }
    State public currentState;

    address public partyA;
    address public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint public executionDate;
    uint public effectivePeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    bool public buyoutStatus;
    uint public buyoutAmount;
    bool public productInspectionStatus;
    uint public nonConformityNoticeDate;
    string public nonConformityDetails;
    bool public productReturnStatus;
    uint public endDate;
    bool public isRenewed;
    uint public nonConformityFoundDate;

    event sign_agreement();
    event contract_renewal_check();
    event terminate_agreement();
    event non_conforming_product_found();
    event non_conforming_product_noticed();
    event no_objection_from_counterparty();
    event notify_termination();
    event StateTransition(State from, State to);

    constructor() {
        partyAName = "HOVIONE INTER AG";
        partyBName = "INTERSECT ENT, Inc.";
        partyASigned = false;
        partyBSigned = false;
        executionDate = 1579507200; // 2020-01-20
        effectivePeriod = 5 * 365 days;
        terminationNoticePeriod = 60 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        isTerminated = false;
        buyoutStatus = false;
        buyoutAmount = 50000;
        productInspectionStatus = false;
        nonConformityNoticeDate = 0;
        nonConformityDetails = "";
        productReturnStatus = false;
        endDate = 0;
        isRenewed = false;
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            endDate = executionDate + effectivePeriod;
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > endDate && !isTerminated, "Invalid renewal check.");
        isRenewed = true;
        endDate += effectivePeriod;
        emit contract_renewal_check();
    }

    function terminateAgreement(bool buyoutStatus_, uint buyoutAmount_) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(buyoutStatus_, "Buyout status is false.");
        terminationDate = block.timestamp;
        buyoutAmount = buyoutAmount_;
        safeTransfer(payable(partyA == msg.sender ? partyB : partyA), buyoutAmount_);
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function nonConformingProductFound(bool productInspectionStatus_) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(productInspectionStatus_, "Product inspection status is false.");
        nonConformityFoundDate = block.timestamp;
        nonConformityDetails = "Product doesn't meet specifications";
        emit non_conforming_product_found();
    }

    function nonConformingProductNoticed() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(nonConformityFoundDate != 0 && block.timestamp <= nonConformityFoundDate + 30 days, "Invalid non-conformity notice.");
        nonConformityNoticeDate = block.timestamp;
        emit non_conforming_product_noticed();
    }

    function noObjectionFromCounterparty() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(nonConformityNoticeDate != 0 && block.timestamp >= nonConformityNoticeDate + 20 days, "Invalid no objection.");
        productReturnStatus = true;
        emit no_objection_from_counterparty();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= endDate - terminationNoticePeriod && terminationNoticeDate == 0, "Invalid termination notice.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreementByNotice() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Invalid termination by notice.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

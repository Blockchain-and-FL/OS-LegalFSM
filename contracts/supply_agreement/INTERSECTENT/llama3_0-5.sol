pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, completed }
    State public currentState;
    address public partyA;
    address public partyB;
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
    bool public isRenewed;
    uint public endDate;
    uint public renewPeriod;

    event sign_agreement();
    event contract_renewal_check();
    event terminate_agreement();
    event non_conforming_product_found();
    event non_conforming_product_noticed();
    event no_objection_from_counterparty();
    event notify_termination();
    event StateTransition(State from, State to);

    constructor() {
        partyA = payable(address(0x5B38Da6a701c568545dCfcB03FcB875f56beddC4));
        partyB = payable(address(0x5B38Da6a701c568545dCfcB03FcB875f56beddC4));
        executionDate = 1579490400; // 2020-01-20
        effectivePeriod = 5 * 365 days;
        terminationNoticePeriod = 60 days;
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
        require(block.timestamp > endDate && !isTerminated, "Invalid contract renewal.");
        isRenewed = true;
        endDate = endDate + renewPeriod;
        emit contract_renewal_check();
    }

    function terminateAgreement(bool buyoutStatus, uint amount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(buyoutStatus, "Buyout status is false.");
        terminationDate = block.timestamp;
        buyoutAmount = amount;
        safeTransfer(payable(partyA == msg.sender ? partyB : partyA), amount);
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }


    function nonConformingProductFound(bool productInspectionStatus) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(productInspectionStatus, "Product inspection status is false.");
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

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Invalid termination.");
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

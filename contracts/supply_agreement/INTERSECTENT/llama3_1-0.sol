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
    uint public nonConformityFoundDate;
    string public nonConformityDetails;

    bool public productReturnStatus;

    event sign_agreement();
    event contract_renewal_check();
    event terminate_agreement();
    event non_conforming_product_found();
    event non_conforming_product_noticed();
    event no_objection_from_counterparty();
    event notify_termination();

    constructor(string memory _partyAName, string memory _partyBName, uint _executionDate, uint _effectivePeriod, uint _terminationNoticePeriod, uint _buyoutAmount) public {
        partyAName = _partyAName;
        partyBName = _partyBName;
        executionDate = _executionDate;
        effectivePeriod = _effectivePeriod;
        terminationNoticePeriod = _terminationNoticePeriod;
        buyoutAmount = _buyoutAmount;
        currentState = State.draft;
    }

    modifier onlyPartyA() {
        require(msg.sender == partyA, "Unauthorized party.");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Unauthorized party.");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        _;
    }

    function signAgreement() public onlyEitherParty {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            uint endDate = executionDate + effectivePeriod;
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck() public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= executionDate + effectivePeriod, "Renewal time not reached.");
        require(!isTerminated, "Contract already terminated.");
        isRenewed = true;
        endDate = endDate + effectivePeriod;
        emit contract_renewal_check();
    }

    function terminateAgreement(bool _buyoutStatus, uint _buyoutAmount) public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(_buyoutStatus, "Buyout status is false.");
        terminationDate = block.timestamp;
        buyoutAmount = _buyoutAmount;
        isTerminated = true;
        safeTransfer(payable(partyB), _buyoutAmount);
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function nonConformingProductFound(bool _productInspectionStatus) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(_productInspectionStatus, "Product inspection status is false.");
        nonConformityFoundDate = block.timestamp;
        nonConformityDetails = "Product doesn't meet specifications";
        emit non_conforming_product_found();
    }

    function nonConformingProductNoticed() public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(nonConformityFoundDate != 0, "Non-conformity not found.");
        require(block.timestamp <= nonConformityFoundDate + 30 days, "Notice time passed.");
        nonConformityNoticeDate = block.timestamp;
        emit non_conforming_product_noticed();
    }

    function noObjectionFromCounterparty() public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(nonConformityNoticeDate != 0, "Non-conformity not noticed.");
        require(block.timestamp >= nonConformityNoticeDate + 20 days, "Objection time not reached.");
        productReturnStatus = true;
        emit no_objection_from_counterparty();
    }

    function notifyTermination() public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= executionDate + effectivePeriod - terminationNoticePeriod, "Termination notice time not reached.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreementByNotice() public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= executionDate + effectivePeriod, "Termination time not reached.");
        require(terminationNoticeDate != 0, "Termination notice not given.");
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

    event StateTransition(State from, State to);
}

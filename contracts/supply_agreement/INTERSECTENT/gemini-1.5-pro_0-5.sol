pragma solidity ^0.8.0;

enum State { draft, active, terminated }

contract ContractAgreement {
    address payable public partyA;
    address payable public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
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
    bool public productReturnStatus;
    bool public isRenewed;
    uint256 public renewPeriod = 365 days; // Example renew period

    State public currentState;

    event StateTransition(State from, State to);
    event sign_agreement();
    event contract_renewal_check();
    event terminate_agreement();
    event non_conforming_product_found();
    event non_conforming_product_noticed();
    event no_objection_from_counterparty();
    event notify_termination();
    event make_payment();



    constructor(address payable _partyA, address payable _partyB) {
        partyAName = "HOVIONE INTER AG";
        partyBName = "INTERSECT ENT, Inc.";
        partyA = _partyA;
        partyB = _partyB;
        partyASigned = false;
        partyBSigned = false;
        executionDate = 1579526400; //"2020-01-20"
        effectivePeriod = 5 * 365 days;
        terminationNoticePeriod = 60 days;
        isTerminated = false;
        buyoutAmount = 50000;
        currentState = State.draft;
    }

    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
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
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met.");

        isRenewed = true;
        endDate = endDate + renewPeriod;
        emit contract_renewal_check();
    }

    function terminateAgreement(bool _buyoutStatus, uint256 _buyoutAmount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");

        if(_buyoutStatus){
            require(_buyoutStatus, "Buyout status is false.");
            terminationDate = block.timestamp;
            buyoutAmount = _buyoutAmount;
            if(msg.sender == partyA){
                safeTransfer(partyB, buyoutAmount);
            } else {
                safeTransfer(partyA, buyoutAmount);
            }
            isTerminated = true;
            currentState = State.terminated;
            emit StateTransition(State.active, State.terminated);
        } else {
            require(block.timestamp < endDate && terminationNoticeDate != 0, "Termination conditions not met.");
            terminationDate = block.timestamp;
            isTerminated = true;
            currentState = State.terminated;
            emit StateTransition(State.active, State.terminated);
        }
        emit terminate_agreement();
    }

    function nonConformingProductFound(bool _productInspectionStatus) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(_productInspectionStatus, "Product inspection status is false.");

        nonConformityFoundDate = block.timestamp;
        nonConformityDetails = "Product doesn't meet specifications";
        emit non_conforming_product_found();
    }

    function nonConformingProductNoticed() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(nonConformityFoundDate != 0 && block.timestamp <= nonConformityFoundDate + 30 days, "Notice time passed.");

        nonConformityNoticeDate = block.timestamp;
        emit non_conforming_product_noticed();
    }

    function noObjectionFromCounterparty() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > nonConformityNoticeDate + 20 days, "Objection period not over.");

        productReturnStatus = true;
        emit no_objection_from_counterparty();
    }


    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late for termination notice.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }
}
pragma solidity ^0.8.0;

contract Agreement {

    struct Party {
        string name;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    uint256 public executionDate;
    uint256 public endDate;
    uint256 public effectivePeriod;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public buyoutStatus;
    uint256 public buyoutAmount;
    bool public productInspectionStatus;
    uint256 public nonConformityNoticeDate;
    uint256 public nonConformityFoundDate;
    string public nonConformityDetails;
    bool public productReturnStatus;
    bool public isRenewed;
    uint256 public renewPeriod; // Adding renewPeriod for contract renewal


    enum State { Draft, Active, Terminated }
    State public currentState;

    event StateChanged(State newState);
    event AgreementSigned(address indexed party);
    event ContractRenewalCheck();
    event TerminateAgreement(bool buyoutStatus, uint256 buyoutAmount);
    event NonConformingProductFound(bool productInspectionStatus);
    event NonConformingProductNoticed();
    event NoObjectionFromCounterparty();
    event NotifyTermination();


    constructor() {
        partyA.name = "HOVIONE INTER AG";
        partyB.name = "INTERSECT ENT, Inc.";
        executionDate = 1579532800; // 2020-01-20
        effectivePeriod = 5 * 365 days;
        terminationNoticePeriod = 60 days;
        buyoutAmount = 50000;
        renewPeriod = 1 * 365 days; // Example renew period

        currentState = State.Draft;
        emit StateChanged(State.Draft);
    }



    function signAgreement() external {
        require(currentState == State.Draft, "Agreement is not in draft state");

        if (msg.sender == address(this)) {  // Simulate either party signing - needs a secure way to determine signing party in real implementation.
             partyA.signed = true; 
             emit AgreementSigned(address(this));

        }


         if (msg.sender == address(this)) { // Simulate either party signing
           partyB.signed = true;
            emit AgreementSigned(address(this));

         }

       

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit StateChanged(State.Active);
        }
    }

    function contractRenewalCheck() external {
        require(currentState == State.Active, "Agreement is not active");
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met");

        isRenewed = true;
        endDate = endDate + renewPeriod;
        emit ContractRenewalCheck();
    }    

    function terminateAgreement(bool _buyoutStatus, uint256 _buyoutAmount) external {
        require(currentState == State.Active, "Agreement is not active");

        if(_buyoutStatus){
             terminationDate = block.timestamp;
            buyoutAmount = _buyoutAmount;
            // Implement transfer logic here.  This is a placeholder and needs a secure transfer mechanism.
            // Example: payable(counterparty).transfer(buyoutAmount);
            isTerminated = true;
            currentState = State.Terminated;
            emit StateChanged(State.Terminated);
            emit TerminateAgreement(_buyoutStatus, _buyoutAmount);
        } else if (terminationNoticeDate != 0 && block.timestamp < endDate){
            terminationDate = block.timestamp;
            isTerminated = true;
            currentState = State.Terminated;
            emit StateChanged(State.Terminated);
            emit TerminateAgreement(_buyoutStatus, _buyoutAmount); 
        }


    }

    function nonConformingProductFound(bool _productInspectionStatus) external {
        require(currentState == State.Active, "Agreement is not active");
        require(msg.sender == address(this) , "Only Party B can report non-conforming product"); // Placeholder - determine partyB in secure way.
        require(_productInspectionStatus, "Product inspection must be true to trigger this event.");


        nonConformityFoundDate = block.timestamp;
        nonConformityDetails = "Product doesn't meet specifications";
        emit NonConformingProductFound(_productInspectionStatus);
    }

    function nonConformingProductNoticed() external {
        require(currentState == State.Active, "Agreement is not active");
        require(msg.sender == address(this), "Only Party B can send a non-conformity notice"); // Placeholder
        require(nonConformityFoundDate != 0 && block.timestamp <= nonConformityFoundDate + 30 days, "Notice must be within 30 days of finding non-conformity");

        nonConformityNoticeDate = block.timestamp;
        emit NonConformingProductNoticed();
    }

    function noObjectionFromCounterparty() external {
        require(currentState == State.Active, "Agreement is not active");
        require(msg.sender == address(this),  "Only Party A can confirm no objection"); // Placeholder
        require(nonConformityNoticeDate != 0 && block.timestamp > nonConformityNoticeDate + 20 days, "Objection period must have passed");

        productReturnStatus = true;
        emit NoObjectionFromCounterparty();
    }

    function notifyTermination() external {
        require(currentState == State.Active, "Agreement is not active");
        require(block.timestamp < endDate - terminationNoticePeriod, "Termination notice must be given before termination notice period deadline");

        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }
}

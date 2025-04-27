// SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.8.0;

contract FSMSimulation {

    enum State { Draft, Active, Terminated }
    State public currentState;
    
    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint public executionDate;
    uint public endDate;
    uint constant effectivePeriod = 30 * 365 days;
    bool public isRenewed;
    uint constant renewPeriod = 1 * 365 days;
    uint constant terminationNoticePeriod = 60 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    uint constant royaltyCOFS = 17;
    uint constant royaltyOther = 7;
    bool public CRAProductionOption;
    uint public CRAProductionOptionDeadline;
    uint constant monthlyRoyaltyPayment = 500;
    uint constant monthlyRoyaltyPeriodLimit = 3 * 365 days;
    uint public postWellStudyCompletionDate;
    uint constant minProductionRate = 1200; // GPM
    uint public wellConstructionDeadline;
    bool public isReimbursed;
    bool public criticalCriterionMet;
    bool public waterConveyanceTransferred;
    bool public insuranceProvided;

    event AgreementSigned();
    event StateTransition(State from, State to);
    event ContractRenewal();
    event TerminationNotice();
    event AgreementTerminated();
    event CRAProductionOptionExercised();
    event RoyaltyCalculated(uint amount);
    event ProductionRateValidated();
    event InsuranceProvided();
    event UnilateralTerminationByCOFS();

    constructor(address payable _partyA, address payable _partyB) {
        partyA = Party({name: "City of Fort Stockton", wallet: _partyA, signed: false});
        partyB = Party({name: "STW Resources Holding Corp", wallet: _partyB, signed: false});
        currentState = State.Draft;
    }

    modifier onlyParty(Party storage _party) {
        require(msg.sender == _party.wallet, "Unauthorized party.");
        _;
    }
    
    function signAgreement() public {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit AgreementSigned();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck() public {
        require(currentState == State.Active, "Invalid state.");
        require(block.timestamp > endDate && !isTerminated, "Cannot renew.");
        isRenewed = true;
        endDate += renewPeriod;
        emit ContractRenewal();
    }

    function notifyTermination() public {
        require(currentState == State.Active, "Invalid state.");
        require(block.timestamp >= endDate - terminationNoticePeriod, "Cannot notify termination.");
        terminationNoticeDate = block.timestamp;
        emit TerminationNotice();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Cannot terminate.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit AgreementTerminated();
        emit StateTransition(State.Active, State.Terminated);
    }

    function exerciseCRAProductionOption() public onlyParty(partyB) {
        require(currentState == State.Active, "Invalid state.");
        require(block.timestamp < CRAProductionOptionDeadline, "Deadline passed.");
        CRAProductionOption = true;
        wellConstructionDeadline = block.timestamp + 365 days;
        emit CRAProductionOptionExercised();
    }

    function calculateRoyaltyLocal(uint localSalesRevenue) public onlyParty(partyB) {
        require(currentState == State.Active, "Invalid state.");
        require(!CRAProductionOption, "CRA Production Option is active.");
        uint royaltyAmount = (localSalesRevenue * royaltyCOFS) / 1000;
        safeTransfer(partyA.wallet, royaltyAmount);
        emit RoyaltyCalculated(royaltyAmount);
    }

    function calculateRoyaltyOther(uint otherSalesRevenue) public onlyParty(partyB) {
        require(currentState == State.Active, "Invalid state.");
        require(!CRAProductionOption, "CRA Production Option is active.");
        uint royaltyAmount = (otherSalesRevenue * royaltyOther) / 1000;
        safeTransfer(partyA.wallet, royaltyAmount);
        emit RoyaltyCalculated(royaltyAmount);
    }

    function validateProductionRate(uint actualProductionRate) public onlyParty(partyB) {
        require(currentState == State.Active, "Invalid state.");
        require(actualProductionRate >= minProductionRate, "Production rate not met.");
        criticalCriterionMet = true;
        emit ProductionRateValidated();
    }

    function provideInsurance() public onlyParty(partyB) {
        require(currentState == State.Active, "Invalid state.");
        require(block.timestamp > executionDate, "Contract execution not started.");
        insuranceProvided = true;
        emit InsuranceProvided();
    }

    function unilateralTerminationByCOFS(uint reimbursePartyBCost) public onlyParty(partyA) {
        require(currentState == State.Active, "Invalid state.");
        safeTransfer(partyB.wallet, reimbursePartyBCost);
        currentState = State.Terminated;
        emit UnilateralTerminationByCOFS();
        emit StateTransition(State.Active, State.Terminated);
    }
    
    function safeTransfer(address payable recipient, uint amount) internal {
        require(address(this).balance >= amount, "Insufficient balance in contract.");
        recipient.transfer(amount);
    }
    
    receive() external payable {}
}
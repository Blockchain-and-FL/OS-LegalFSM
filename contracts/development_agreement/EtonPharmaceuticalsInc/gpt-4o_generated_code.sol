// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract LicenseAgreementFSM {
    enum State { Draft, PendingConditions, AwaitingSupplyAgreement, AwaitingFDAAcceptance, FinalVerify, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA = Party("Aucta Pharmaceuticals, Inc.", payable(0xCA35b7d915458EF540aDe6068dFe2F44E8fa733c), false);
    Party public partyB = Party("Eton Pharmaceuticals, Inc.", payable(0xCA35b7d915458EF540aDe6068dFe2F44E8fa733c), false);

    uint256 public fdaDeadline = 1567382400; // "2019-09-02"
    uint256 public netSalesRoyaltyFloor = 15000 ether;
    uint256 public calculationInterval = 120 days;
    uint256 public terminationNoticePeriod = 180 days;
    uint256 public royaltyRate = 15; // 15%
    
    bool public supplyAgreementSigned = false;
    bool public fdaApplicationAccepted = false;
    uint256 public royalty = 0;
    
    // Dates
    uint256 public executionDate;
    uint256 public effectiveDate;
    uint256 public endDate;
    uint256 public nextCalculationDate;
    
    event StateTransition(State from, State to);
    event SignContractByParty(address indexed initiator);
    event SignSupplyAgreement();
    event AcceptFDAApplication();
    event FinalizeConditions();
    event PeriodicCalculateRoyalty(uint256 amount);
    event TerminateContract();
    event ContractExpiration();
    event BreachContract(string reason);
    event EnforceExclusivity();

    constructor() {
        currentState = State.Draft;
    }

    // Utility functions
    function safeTransfer(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Insufficient funds for transfer.");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }

    // State transitions
    function signContractByParty() public {
        require(currentState == State.Draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        }else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            currentState = State.PendingConditions;
            emit StateTransition(State.Draft, State.PendingConditions);
        }
        
        emit SignContractByParty(msg.sender);
    }

    function pendingCondition1() public {
        require(currentState == State.PendingConditions, "Invalid state transition.");
        currentState = State.AwaitingSupplyAgreement;
        emit StateTransition(State.PendingConditions, State.AwaitingSupplyAgreement);
    }

    function pendingCondition2() public {
        require(currentState == State.PendingConditions, "Invalid state transition.");
        currentState = State.AwaitingFDAAcceptance;
        emit StateTransition(State.PendingConditions, State.AwaitingFDAAcceptance);
    }

    function signSupplyAgreement() public {
        require(currentState == State.AwaitingSupplyAgreement, "Invalid state transition.");
        require(block.timestamp <= executionDate + 45 days, "Signing period expired.");
        
        supplyAgreementSigned = true;
        currentState = State.FinalVerify;
        emit SignSupplyAgreement();
        emit StateTransition(State.AwaitingSupplyAgreement, State.FinalVerify);
    }

    function acceptFDAApplication() public {
        require(currentState == State.AwaitingFDAAcceptance, "Invalid state transition.");
        require(block.timestamp <= fdaDeadline, "FDA deadline passed.");
        
        fdaApplicationAccepted = true;
        currentState = State.FinalVerify;
        emit AcceptFDAApplication();
        emit StateTransition(State.AwaitingFDAAcceptance, State.FinalVerify);
    }

    function finalizeConditions() public {
        require(currentState == State.FinalVerify, "Invalid state transition.");
        require(supplyAgreementSigned && fdaApplicationAccepted, "All conditions not met.");
        
        effectiveDate = block.timestamp;
        currentState = State.Active;
        emit FinalizeConditions();
        emit StateTransition(State.FinalVerify, State.Active);
    }

    function periodicCalculateRoyalty(uint256 salesAmount) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(salesAmount > netSalesRoyaltyFloor, "Below sales royalty floor.");
        require(block.timestamp <= nextCalculationDate, "Calculation period expired.");

        royalty = (salesAmount * royaltyRate) / 100;
        safeTransfer(partyB.wallet, royalty);
        nextCalculationDate = block.timestamp + calculationInterval;

        emit PeriodicCalculateRoyalty(royalty);
    }

    function terminateContract() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > effectiveDate + terminationNoticePeriod, "Termination period not reached.");

        endDate = block.timestamp;
        currentState = State.Terminated;
        emit TerminateContract();
        emit StateTransition(State.Active, State.Terminated);
    }

    function contractExpiration() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > endDate, "Contract has not expired yet.");

        transferOwnershipToPartyA();
        currentState = State.Terminated;
        emit ContractExpiration();
        emit StateTransition(State.Active, State.Terminated);
    }

    function breachContract(bool breachFlag, string memory breachReason, uint256 damageFee) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(breachFlag, "No breach occurred.");

        safeTransfer(payable(msg.sender), damageFee);
        transferOwnershipToPartyA();
        currentState = State.Terminated;
        endDate = block.timestamp;
        emit BreachContract(breachReason);
        emit StateTransition(State.Active, State.Terminated);
    }

    function enforceExclusivity(uint256 developedProducts) public {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(block.timestamp <= endDate + 2 * 365 days, "Exclusivity period expired.");
        require(developedProducts > 2, "Developed products below threshold.");

        currentState = State.Violated;
        emit EnforceExclusivity();
        emit StateTransition(State.Terminated, State.Violated);
    }

    function transferOwnershipToPartyA() internal {
        // Logic to transfer ownership to partyA.
        // This is a placeholder function for the scope of this example.
    }
}

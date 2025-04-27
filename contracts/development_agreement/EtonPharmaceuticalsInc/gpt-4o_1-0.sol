// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    address public partyA;
    address public partyB;
    bool public partyASigned = false;
    bool public partyBSigned = false;
    uint256 public executionDate;
    uint256 public fdaDeadline = 1567382400; // 2019-09-02
    uint256 public netSalesRoyaltyFloor = 15000;
    uint256 public calculationInterval = 120 days;
    address public licenseOwnership;
    uint256 public terminationNoticePeriod = 180 days;
    bool public supplyAgreementSigned = false;
    bool public fdaApplicationAccepted = false;
    uint256 public royalty = 0;
    uint256 public royaltyRate = 15;
    uint256 public effectiveDate;
    uint256 public nextCalculationDate;
    uint256 public endDate;
    State public currentState;
    
    enum State {
        draft,
        pending_conditions,
        awaiting_supply_agreement,
        awaiting_fda_acceptance,
        final_verify,
        active,
        terminated,
        violated
    }

    event StateTransition(State fromState, State toState);
    event SignContractByParty(address party);
    event SupplyAgreementSigned();
    event FDAApplicationAccepted();
    event FinalizeConditions();
    event PeriodicCalculateRoyalty(uint256 royalty);
    event TerminateContract();
    event ContractExpiration();
    event BreachContract(string breachReason, uint256 damageFee);
    event EnforceExclusivity(uint256 developedProducts);

    modifier onlyPartyA() {
        require(msg.sender == partyA, "Unauthorized: Not PartyA");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Unauthorized: Not PartyB");
        _;
    }

    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        licenseOwnership = _partyB;
        currentState = State.draft;
    }
    
    function signContractByParty() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");

        if (msg.sender == partyA) {
            partyASigned = true;
        } 
        if (msg.sender == partyB) {
            partyBSigned = true;
        }
        
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            currentState = State.pending_conditions;
            emit StateTransition(State.draft, State.pending_conditions);
        }

        emit SignContractByParty(msg.sender);
    }

    function pendingCondition1() public {
        require(currentState == State.pending_conditions, "Invalid state transition.");
        currentState = State.awaiting_supply_agreement;
        emit StateTransition(State.pending_conditions, State.awaiting_supply_agreement);
    }

    function pendingCondition2() public {
        require(currentState == State.pending_conditions, "Invalid state transition.");
        currentState = State.awaiting_fda_acceptance;
        emit StateTransition(State.pending_conditions, State.awaiting_fda_acceptance);
    }

    function signSupplyAgreement() public {
        require(currentState == State.awaiting_supply_agreement, "Invalid state transition.");
        require(block.timestamp <= executionDate + 45 days, "Supply agreement signing period passed.");
        supplyAgreementSigned = true;
        currentState = State.final_verify;
        emit SupplyAgreementSigned();
        emit StateTransition(State.awaiting_supply_agreement, State.final_verify);
    }

    function acceptFDAApplication() public {
        require(currentState == State.awaiting_fda_acceptance, "Invalid state transition.");
        require(block.timestamp <= fdaDeadline, "FDA deadline passed.");
        fdaApplicationAccepted = true;
        currentState = State.final_verify;
        emit FDAApplicationAccepted();
        emit StateTransition(State.awaiting_fda_acceptance, State.final_verify);
    }

    function finalizeConditions() public {
        require(currentState == State.final_verify, "Invalid state transition.");
        require(supplyAgreementSigned && fdaApplicationAccepted, "Conditions not satisfied.");
        effectiveDate = block.timestamp;
        currentState = State.active;
        emit FinalizeConditions();
        emit StateTransition(State.final_verify, State.active);
    }

    function periodicCalculateRoyalty(uint256 salesAmount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(salesAmount > netSalesRoyaltyFloor, "Sales amount below floor.");
        require(block.timestamp < nextCalculationDate, "Calculation date passed.");
        royalty = (salesAmount * royaltyRate) / 100;
        safeTransfer(payable(partyB), royalty);
        nextCalculationDate = block.timestamp + calculationInterval;
        emit PeriodicCalculateRoyalty(royalty);
    }

    function terminateContract() public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > effectiveDate + 180 days, "Termination period not reached.");
        endDate = block.timestamp;
        currentState = State.terminated;
        emit TerminateContract();
        emit StateTransition(State.active, State.terminated);
    }

    function contractExpiration() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate, "End date not reached.");
        licenseOwnership = partyA;
        currentState = State.terminated;
        emit ContractExpiration();
        emit StateTransition(State.active, State.terminated);
    }

    function breachContract(bool breachFlag, string memory breachReason, uint256 damageFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(breachFlag, "No breach flagged.");
        endDate = block.timestamp;
        licenseOwnership = partyA;
        currentState = State.terminated;
        emit BreachContract(breachReason, damageFee);
        emit StateTransition(State.active, State.terminated);
    }
    
    function enforceExclusivity(uint256 developedProducts) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(block.timestamp <= endDate + 2 * 365 days, "Exclusivity enforcement period passed.");
        require(developedProducts > 2, "Not enough developed products.");
        currentState = State.violated;
        emit EnforceExclusivity(developedProducts);
        emit StateTransition(State.terminated, State.violated);
    }
    
    function safeTransfer(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Insufficient balance for transfer");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed!");
    }

    receive() external payable {}
}
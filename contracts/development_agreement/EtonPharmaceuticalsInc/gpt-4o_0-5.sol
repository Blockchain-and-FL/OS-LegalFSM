// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract PharmaceuticalContract {
    enum State { Draft, PendingConditions, AwaitingSupplyAgreement, AwaitingFDAAcceptance, FinalVerify, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        bool signed;
        address payable wallet;
    }

    Party public partyA = Party("Aucta Pharmaceuticals, Inc.", false, payable(0x123...)); // Replace with actual address
    Party public partyB = Party("Eton Pharmaceuticals, Inc.", false, payable(0x456...)); // Replace with actual address

    uint256 public fdaDeadline = 1567382400; // "2019-09-02" in Unix timestamp
    uint256 public royaltyRate = 15; // 15%
    uint256 public executionDate;
    uint256 public netSalesRoyaltyFloor = 15000 ether; // $15000
    uint256 public calculationInterval = 120 days;
    address public licenseOwnership = partyB.wallet;
    uint256 public terminationNoticePeriod = 180 days;
    bool public supplyAgreementSigned = false;
    bool public fdaApplicationAccepted = false;
    uint256 public royalty;
    uint256 public effectiveDate;
    uint256 public nextCalculationDate;
    uint256 public endDate;

    event StateTransition(State from, State to);
    event SignContractByParty(address indexed party);
    event PendingCondition1();
    event PendingCondition2();
    event SignSupplyAgreement();
    event AcceptFDAApplication();
    event FinalizeConditions();
    event PeriodicCalculateRoyalty(uint256 salesAmount, uint256 royalty);
    event TerminateContract();
    event ContractExpiration();
    event BreachContract(address indexed party, string breachReason, uint256 damageFee);
    event EnforceExclusivity(uint256 developedProducts);

    constructor() {
        currentState = State.Draft;
    }

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    function signContractByParty() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        emit SignContractByParty(msg.sender);
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            currentState = State.PendingConditions;
            emit StateTransition(State.Draft, State.PendingConditions);
        }
    }

    function pendingCondition1() public {
        require(currentState == State.PendingConditions, "Invalid state transition.");
        currentState = State.AwaitingSupplyAgreement;
        emit PendingCondition1();
        emit StateTransition(State.PendingConditions, State.AwaitingSupplyAgreement);
    }

    function pendingCondition2() public {
        require(currentState == State.PendingConditions, "Invalid state transition.");
        currentState = State.AwaitingFDAAcceptance;
        emit PendingCondition2();
        emit StateTransition(State.PendingConditions, State.AwaitingFDAAcceptance);
    }

    function signSupplyAgreement() public onlyParty {
        require(currentState == State.AwaitingSupplyAgreement, "Invalid state transition.");
        require(block.timestamp <= executionDate + 45 days, "Supply agreement signing period passed.");
        supplyAgreementSigned = true;
        currentState = State.FinalVerify;
        emit SignSupplyAgreement();
        emit StateTransition(State.AwaitingSupplyAgreement, State.FinalVerify);
    }

    function acceptFDAApplication() public onlyParty {
        require(currentState == State.AwaitingFDAAcceptance, "Invalid state transition.");
        require(block.timestamp <= fdaDeadline, "FDA deadline passed.");
        fdaApplicationAccepted = true;
        currentState = State.FinalVerify;
        emit AcceptFDAApplication();
        emit StateTransition(State.AwaitingFDAAcceptance, State.FinalVerify);
    }

    function finalizeConditions() public onlyParty {
        require(currentState == State.FinalVerify, "Invalid state transition.");
        require(supplyAgreementSigned && fdaApplicationAccepted, "Conditions not met.");
        effectiveDate = block.timestamp;
        currentState = State.Active;
        emit FinalizeConditions();
        emit StateTransition(State.FinalVerify, State.Active);
    }

    function periodicCalculateRoyalty(uint256 salesAmount) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(salesAmount > netSalesRoyaltyFloor, "Sales amount below royalty floor.");
        require(block.timestamp <= nextCalculationDate, "Calculation date passed.");
        royalty = (salesAmount * royaltyRate) / 100;
        safeTransfer(partyB.wallet, royalty);
        nextCalculationDate = block.timestamp + calculationInterval;
        emit PeriodicCalculateRoyalty(salesAmount, royalty);
    }

    function terminateContract() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Only partyB can terminate the contract.");
        require(block.timestamp >= effectiveDate + terminationNoticePeriod, "Termination notice period not met.");
        endDate = block.timestamp;
        currentState = State.Terminated;
        emit TerminateContract();
        emit StateTransition(State.Active, State.Terminated);
    }

    function contractExpiration() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp >= endDate, "Contract expiration period not met.");
        licenseOwnership = partyA.wallet;
        endDate = block.timestamp;
        currentState = State.Terminated;
        emit ContractExpiration();
        emit StateTransition(State.Active, State.Terminated);
    }

    function breachContract(bool breachFlag, string memory breachReason, uint256 damageFee) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(breachFlag, "No breach flag set.");
        endDate = block.timestamp;
        licenseOwnership = partyA.wallet;
        currentState = State.Terminated;
        emit BreachContract(msg.sender, breachReason, damageFee);
        emit StateTransition(State.Active, State.Terminated);
    }

    function enforceExclusivity(uint256 developedProducts) public onlyParty {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(block.timestamp <= endDate + 2 * 365 days, "Exclusivity enforcement period passed.");
        require(developedProducts > 2, "Not enough developed products.");
        currentState = State.Violated;
        emit EnforceExclusivity(developedProducts);
        emit StateTransition(State.Terminated, State.Violated);
    }

    function safeTransfer(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Insufficient balance for transfer.");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }

    receive() external payable {}
}
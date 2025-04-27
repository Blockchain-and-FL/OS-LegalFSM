// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract PharmaceuticalContract {
    enum State {
        draft,
        active,
        pending_conditions,
        awaiting_supply_agreement,
        awaiting_fda_acceptance,
        final_verify,
        terminated,
        violated
    }
    State currentState = State.draft;
    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    bool partyASigned;
    bool partyBSigned;
    uint256 fdaDeadline;
    uint256 royaltyRate;
    uint256 netSalesRoyaltyFloor;
    uint256 calculationInterval;
    address licenseOwnership;
    uint256 terminationNoticePeriod;
    uint256 executionDate;
    uint256 effectiveDate;
    bool supplyAgreementSigned;
    bool fdaApplicationAccepted;
    uint256 salesAmount;
    uint256 nextCalculationDate;
    uint256 endDate;
    uint256 damage_fee;

    event sign_contract_by_party(address indexed party);
    event pending_condition1();
    event pending_condition2();
    event sign_supply_agreement();
    event accept_fda_application();
    event finalize_conditions();
    event periodic_calculate_royalty();
    event terminate_contract();
    event contract_expiration();
    event breach_contract(address indexed party, string reason);
    event enforce_exclusivity(uint developedProducts);
    event StateTransition(State from, State to);

    // Modifiers
    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Not a party");
        _;
    }

    constructor(address payable _partyA, address payable _partyB, uint256 _fdaDeadline, uint256 _netSalesRoyaltyFloor) {
        partyA.name = "Aucta Pharmaceuticals, Inc.";
        partyB.name = "Eton Pharmaceuticals, Inc.";
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
        fdaDeadline = _fdaDeadline;
        royaltyRate = 1500; // 15%
        netSalesRoyaltyFloor = _netSalesRoyaltyFloor;
        calculationInterval = 120 days;
        licenseOwnership = _partyB;
        terminationNoticePeriod = 180 days;
        currentState = State.draft;
    }

    function signContractByParty() public onlyParty {
        currentState == State.draft;
        if (msg.sender == partyA.wallet) {
            partyASigned = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
        }
        currentState = State.active;
        emit sign_contract_by_party(msg.sender);
        emit StateTransition(State.draft, State.pending_conditions);
    }

    function pendingCondition1() public {
        require(currentState == State.pending_conditions, "Invalid state transition.");
        currentState = State.awaiting_supply_agreement;
        emit pending_condition1();
        emit StateTransition(State.pending_conditions, State.awaiting_supply_agreement);
    }

    function pendingCondition2() public {
        require(currentState == State.pending_conditions, "Invalid state transition.");
        currentState = State.awaiting_fda_acceptance;
        emit pending_condition2();
        emit StateTransition(State.pending_conditions, State.awaiting_fda_acceptance);
    }
    function signSupplyAgreement() public {
        require(currentState == State.awaiting_supply_agreement, "Invalid state transition.");
        require(block.timestamp <= executionDate + 45 days, "Signing time passed.");
        supplyAgreementSigned = true;
        currentState = State.final_verify;
        emit sign_supply_agreement();
        emit StateTransition(State.awaiting_supply_agreement, State.final_verify);
    }

    function acceptFdaApplication() public {
        require(currentState == State.awaiting_fda_acceptance, "Invalid state transition.");
        require(block.timestamp <= fdaDeadline, "Deadline passed.");
        fdaApplicationAccepted = true;
        currentState = State.final_verify;
        emit accept_fda_application();
        emit StateTransition(State.awaiting_fda_acceptance, State.final_verify);
}

    function finalizeConditions() public {
        require(currentState == State.final_verify, "Invalid state transition.");
        require(supplyAgreementSigned && fdaApplicationAccepted, "Conditions not met.");
        effectiveDate = block.timestamp;
        currentState = State.active;
        emit finalize_conditions();
        emit StateTransition(State.final_verify, State.active);
    }

    function periodicCalculateRoyalty() public {
        require(currentState == State.active, "Invalid state transition.");
        require(salesAmount > netSalesRoyaltyFloor, "Sales amount too small.");
        require(block.timestamp <= nextCalculationDate, "Calculation date passed.");
        uint256 royalty = salesAmount * royaltyRate / 100;
        safeTransfer(payable(partyB.wallet),royalty);
        nextCalculationDate = block.timestamp + calculationInterval;
        emit periodic_calculate_royalty();
        emit StateTransition(State.active, State.active);
    }

    function terminateContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp >= effectiveDate + terminationNoticePeriod, "Termination time not reached yet.");
        endDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_contract();
        emit StateTransition(State.active, State.terminated);
    }

    function contractExpiration() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= endDate, "Contract has not expired yet.");
        licenseOwnership = partyA.wallet;
        endDate = block.timestamp;
        currentState = State.terminated;
        emit contract_expiration();
        emit StateTransition(State.active, State.terminated);
    }

    function breachContract(bool breachFlag, string memory breachReason, uint256 _damage_fee) public onlyParty {
        require(currentState == State.active, "Invalid state transition.");
        require(breachFlag, "Breach flag is false.");
        damage_fee = _damage_fee;
        licenseOwnership = partyA.wallet;
        endDate = block.timestamp;
        currentState = State.terminated;
        emit breach_contract(msg.sender, breachReason);
        emit StateTransition(State.active, State.terminated);
    }

    function enforceExclusivity(uint256 developedProducts) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(block.timestamp <= endDate + 2 * 365 days, "Enforcement time passed.");
        require(developedProducts > 2, "Not enough products developed.");
        currentState = State.violated;
        emit enforce_exclusivity(developedProducts);
        emit StateTransition(State.terminated, State.violated);
    }


    function safeTransfer(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Insufficient funds for transfer.");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }
}
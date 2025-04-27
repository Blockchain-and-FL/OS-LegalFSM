// SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.8.0;

contract PharmaceuticalContract {
    // State variables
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

    // Initiate contract state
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

    // Initiate parties
    address public partyA = bridge.wallet;
    address public partyB = eton.wallet;

    // Events
    event sign_contract_by_party(State oldState, State newState);
    event sign_supply_agreement(State oldState, State newState);
    event accept_fda_application(State oldState, State newState);
    event finalize_conditions(State oldState, State newState);
    event periodic_calculate_royalty(State oldState, State newState);
    event terminate_contract(State oldState, State newState);
    event contract_expiration(State oldState, State newState);
    event breach_contract(State oldState, State newState, uint256 breachReason, uint256 damage_fee);
    event enforce_exclusivity(State oldState, State newState, uint256 developedProducts);

    // Modifiers
    modifier onlyParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Not a party");
        _;
    }
    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only partyB can call this function");
        _;
    }

    function signContractByParty() public onlyParty {
        currentState == State.draft;
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
        }
        currentState = State.active;
        emit sign_contract_by_party(State.draft, State.active);
    }

    function signSupplyAgreement() public {
        require(currentState == State.awaiting_supply_agreement, "Invalid state transition.");
        require(block.timestamp <= executionDate + 45 days, "Signing time passed.");
        supplyAgreementSigned = true;
        currentState = State.final_verify;
        emit sign_supply_agreement(State.awaiting_supply_agreement, State.final_verify);
    }

    function acceptFdaApplication() public {
        require(currentState == State.awaiting_fda_acceptance, "Invalid state transition.");
        require(block.timestamp <= fdaDeadline, "Deadline passed.");
        fdaApplicationAccepted = true;
        currentState = State.final_verify;
        emit accept_fda_application(State.awaiting_fda_acceptance, State.final_verify);
    }

    function finalizeConditions() public {
        require(currentState == State.final_verify, "Invalid state transition.");
        require(supplyAgreementSigned && fdaApplicationAccepted, "Conditions not met.");
        effectiveDate = block.timestamp;
        currentState = State.effective;
        emit finalize_conditions(State.final_verify, State.effective);
    }

    function periodicCalculateRoyalty() public {
        require(currentState == State.active, "Invalid state transition.");
        require(salesAmount > netSalesRoyaltyFloor, "Sales amount too small.");
        require(block.timestamp <= nextCalculationDate, "Calculation date passed.");
        uint256 royalty = salesAmount * royaltyRate / 100;
        (bool success, ) = partyB.call{value: royalty}("");
        require(success, "Transfer failed.");
        nextCalculationDate = block.timestamp + calculationInterval;
        emit periodic_calculate_royalty(State.active, State.active);
    }

    function terminateContract() public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= effectiveDate + terminationNoticePeriod, "Termination time not reached yet.");
        endDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_contract(State.active, State.terminated);
    }

    function contractExpiration() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= endDate, "Contract has not expired yet.");
        licenseOwnership = partyA;
        endDate = block.timestamp;
        currentState = State.terminated;
        emit contract_expiration(State.active, State.terminated);
    }

    function breachContract(bool breachFlag, uint256 breachReason, uint256 _damage_fee) public onlyParty {
        require(currentState == State.active, "Invalid state transition.");
        require(breachFlag, "Breach flag is false.");
        damage_fee = _damage_fee;
        licenseOwnership = partyA;
        endDate = block.timestamp;
        currentState = State.terminated;
        emit breach_contract(State.active, State.terminated, breachReason, _damage_fee);
    }

    function enforceExclusivity(uint256 developedProducts) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(block.timestamp <= endDate + 2 years, "Enforcement time passed.");
        require(developedProducts > 2, "Not enough products developed.");
        currentState = State.violated;
        emit enforce_exclusivity(State.terminated, State.violated, developedProducts);
    }
}
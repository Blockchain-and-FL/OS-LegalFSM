pragma solidity ^0.8.0;

contract ContractManagement {
    enum State { draft, pending_conditions, awaiting_supply_agreement, awaiting_fda_acceptance, final_verify, active, terminated, violated }

    address public partyA;
    address public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint public fdaDeadline;
    uint public royaltyRate; // 15%
    uint public executionDate;
    uint public netSalesRoyaltyFloor; // $15000
    uint public calculationInterval; // 120 days
    address public licenseOwnership;
    uint public terminationNoticePeriod; // 180 days
    bool public supplyAgreementSigned;
    bool public fdaApplicationAccepted;
    uint public royalty;
    uint public nextCalculationDate;
    uint public effectiveDate;
    uint public endDate;
    uint public damageFee;
    string public breachReason;
    address[] public developedProducts;

    constructor() {
        partyAName = "Aucta Pharmaceuticals, Inc.";
        partyBName = "Eton Pharmaceuticals, Inc.";
        partyASigned = false;
        partyBSigned = false;
        fdaDeadline = 1567344000; // September 2, 2019
        royaltyRate = 15;
        executionDate = 0;
        netSalesRoyaltyFloor = 15000;
        calculationInterval = 120 days;
        licenseOwnership = partyB;
        terminationNoticePeriod = 180 days;
        supplyAgreementSigned = false;
        fdaApplicationAccepted = false;
        royalty = 0;
        nextCalculationDate = 0;
        effectiveDate = 0;
        endDate = 0;
        damageFee = 0;
        breachReason = '';
        developedProducts = new address[](0);
        currentState = State.draft;
    }

    function signContractByParty(bool isPartyA) public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (isPartyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
        }
        currentState = State.pending_conditions;
        emit sign_contract_by_party();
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
        require(block.timestamp <= executionDate + 45 days, "Supply agreement signing time passed.");
        supplyAgreementSigned = true;
        currentState = State.final_verify;
        emit sign_supply_agreement();
        emit StateTransition(State.awaiting_supply_agreement, State.final_verify);
    }

    function acceptFDAApplication() public {
        require(currentState == State.awaiting_fda_acceptance, "Invalid state transition.");
        require(block.timestamp <= fdaDeadline, "FDA application acceptance time passed.");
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

    function periodicCalculateRoyalty(uint salesAmount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(salesAmount > netSalesRoyaltyFloor, "Sales amount below royalty floor.");
        require(block.timestamp <= nextCalculationDate, "Calculation period not reached.");
        royalty = (salesAmount * royaltyRate) / 100;
        safeTransfer(payable(partyB), royalty);
        nextCalculationDate = block.timestamp + calculationInterval;
        emit periodic_calculate_royalty();
    }

    function terminateContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= effectiveDate + terminationNoticePeriod, "Termination notice period not reached.");
        endDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_contract();
        emit StateTransition(State.active, State.terminated);
    }

    function contractExpiration() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= endDate, "Contract expiration date not reached.");
        licenseOwnership = partyA;
        endDate = block.timestamp;
        currentState = State.terminated;
        emit contract_expiration();
        emit StateTransition(State.active, State.terminated);
    }

    function breachContract(bool breachFlag, string memory breachReasonInput, uint damageFeeInput) public {
        require(currentState == State.active, "Invalid state transition.");
        require(breachFlag, "Breach flag not set.");
        damageFee = damageFeeInput;
        breachReason = breachReasonInput;
        licenseOwnership = partyA;
        endDate = block.timestamp;
        currentState = State.terminated;
        emit breach_contract();
        emit StateTransition(State.active, State.terminated);
    }

    function enforceExclusivity(address[] memory developedProductsInput) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(block.timestamp <= endDate + 2 * 365 days, "Exclusivity enforcement time passed.");
        require(developedProductsInput.length > 2, "Insufficient developed products.");
        developedProducts = developedProductsInput;
        currentState = State.violated;
        emit enforce_exclusivity();
        emit StateTransition(State.terminated, State.violated);
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }

    event sign_contract_by_party();
    event pending_condition1();
    event pending_condition2();
    event sign_supply_agreement();
    event accept_fda_application();
    event finalize_conditions();
    event periodic_calculate_royalty();
    event terminate_contract();
    event contract_expiration();
    event breach_contract();
    event enforce_exclusivity();
    event StateTransition(State prevState, State nextState);
}

pragma solidity ^0.8.0;

contract Contract {
    enum State { draft, pending_conditions, awaiting_supply_agreement, awaiting_fda_acceptance, final_verify, active, terminated, violated }
    State public currentState;

    address public partyA;
    address public partyB;
    bool public partyASigned;
    bool public partyBSigned;
    uint public fdaDeadline;
    uint public royaltyRate;
    uint public netSalesRoyaltyFloor;
    uint public calculationInterval;
    address public licenseOwnership;
    uint public terminationNoticePeriod;
    bool public supplyAgreementSigned;
    bool public fdaApplicationAccepted;
    uint public royalty;
    uint public executionDate;
    uint public effectiveDate;
    uint public nextCalculationDate;
    uint public endDate;
    uint public damageFee;
    string public breachReason;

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

    constructor() {
        partyA = payable(0x5B38Da6a701c568545dCfcB03FcB875f56beddC4);
        partyB = payable(0x5B38Da6a701c568545dCfcB03FcB875f56beddC4);
        //partyA = payable(address("Aucta Pharmaceuticals, Inc."));
        //partyB = payable(address("Eton Pharmaceuticals, Inc."));
        partyASigned = false;
        partyBSigned = false;
        fdaDeadline = 1567401600; // 2019-09-02
        royaltyRate = 15;
        netSalesRoyaltyFloor = 15000;
        calculationInterval = 120 days;
        licenseOwnership = partyB;
        terminationNoticePeriod = 180 days;
        supplyAgreementSigned = false;
        fdaApplicationAccepted = false;
        royalty = 0;
        currentState = State.draft;
    }

    function signContractByParty() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
        }
        currentState = State.pending_conditions;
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
        require(block.timestamp <= nextCalculationDate, "Calculation time passed.");
        royalty = (salesAmount * royaltyRate) / 100;
        safeTransfer(payable(partyB), royalty);
        nextCalculationDate = block.timestamp + calculationInterval;
        emit periodic_calculate_royalty();
        emit StateTransition(State.active, State.active);
    }

    function terminateContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp >= effectiveDate + terminationNoticePeriod, "Termination notice period not met.");
        endDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_contract();
        emit StateTransition(State.active, State.terminated);
    }

    function contractExpiration() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= endDate, "Contract expiration time not met.");
        licenseOwnership = partyA;
        endDate = block.timestamp;
        currentState = State.terminated;
        emit contract_expiration();
        emit StateTransition(State.active, State.terminated);
    }

    function breachContract(bool breachFlag, string memory breachReason, uint damageFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(breachFlag, "Breach flag not set.");
        damageFee = damageFee;
        breachReason = breachReason;
        licenseOwnership = partyA;
        endDate = block.timestamp;
        currentState = State.terminated;
        emit breach_contract(msg.sender, breachReason);
        emit StateTransition(State.active, State.terminated);
    }

    function enforceExclusivity(uint developedProducts) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(block.timestamp <= endDate + 2 * 365 days, "Exclusivity enforcement time passed.");
        require(developedProducts > 2, "Developed products below threshold.");
        currentState = State.violated;
        emit enforce_exclusivity(developedProducts);
        emit StateTransition(State.terminated, State.violated);
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        (bool success, ) = recipient.call{ value: amount }("");
        require(success, "Transfer failed.");
    }
}

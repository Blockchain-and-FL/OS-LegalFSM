pragma solidity ^0.8.0;

contract LicensingAgreement {

    enum State { draft, pending_conditions, awaiting_supply_agreement, awaiting_fda_acceptance, final_verify, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }
    Party public partyA;
    Party public partyB;

    uint256 public fdaDeadline;
    uint256 public royaltyRate; // Stored as basis points (e.g., 1500 for 15%)
    uint256 public executionDate;
    uint256 public netSalesRoyaltyFloor;
    uint256 public calculationInterval;
    address public licenseOwnership;
    uint256 public terminationNoticePeriod;
    bool public supplyAgreementSigned;
    bool public fdaApplicationAccepted;
    uint256 public royalty;
    uint256 public effectiveDate;
    uint256 public endDate;
    uint256 public nextCalculationDate;
    uint256 public salesAmount; // Updated externally
    string public breachReason;
    uint256 public damage_fee;


    event StateTransition(State from, State to);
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
    event make_payment();


    constructor(address payable _partyA, address payable _partyB) {
        partyA.name = "Aucta Pharmaceuticals, Inc.";
        partyB.name = "Eton Pharmaceuticals, Inc.";
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
        fdaDeadline = 1567401600; // "2019-09-02"
        royaltyRate = 1500; // 15%
        netSalesRoyaltyFloor = 15000 * 10**18; // $15,000 in wei
        calculationInterval = 120 days;
        licenseOwnership = _partyB;
        terminationNoticePeriod = 180 days;
        currentState = State.draft;
    }



    function signContractByParty() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            currentState = State.pending_conditions;
            emit StateTransition(State.draft, State.pending_conditions);
        }
        emit sign_contract_by_party();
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
        require(block.timestamp <= executionDate + 45 days, "Time limit exceeded for signing supply agreement.");
        supplyAgreementSigned = true;
        currentState = State.final_verify;
        emit sign_supply_agreement();
        emit StateTransition(State.awaiting_supply_agreement, State.final_verify);
    }

    function acceptFdaApplication() public {
        require(currentState == State.awaiting_fda_acceptance, "Invalid state transition.");
        require(block.timestamp <= fdaDeadline, "FDA deadline passed.");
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

    function periodicCalculateRoyalty(uint256 _salesAmount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(_salesAmount > netSalesRoyaltyFloor, "Sales amount below floor.");
        require(block.timestamp <= nextCalculationDate || nextCalculationDate == 0 , "Next calculation date not reached."); // Allow first calculation

        salesAmount = _salesAmount; // Update sales amount
        royalty = (salesAmount * royaltyRate) / 10000;
        partyB.wallet.transfer(royalty);
        nextCalculationDate = block.timestamp + calculationInterval;
        emit periodic_calculate_royalty();
    }


    function terminateContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp >= effectiveDate + terminationNoticePeriod, "Termination notice period not met."); 
        endDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_contract();
        emit StateTransition(State.active, State.terminated);
    }

    function contractExpiration() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= endDate, "Contract end date not reached.");
        licenseOwnership = partyA.wallet;
        endDate = block.timestamp; // Redundant but included for completeness
        currentState = State.terminated;
        emit contract_expiration();
        emit StateTransition(State.active, State.terminated);
    }

    function breachContract(bool breachFlag, string memory _breachReason, uint256 _damage_fee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(breachFlag, "Breach flag is false.");
        damage_fee = _damage_fee;
        breachReason = _breachReason;
        licenseOwnership = partyA.wallet;
        endDate = block.timestamp;
        currentState = State.terminated;
        emit breach_contract();
        emit StateTransition(State.active, State.terminated);
    }

    function enforceExclusivity(uint256 developedProducts) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(block.timestamp <= endDate + 2 * 365 days, "Time limit exceeded for exclusivity enforcement.");
        require(developedProducts > 2, "Not enough developed products.");
        currentState = State.violated;
        emit enforce_exclusivity();
        emit StateTransition(State.terminated, State.violated);
    }



    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}
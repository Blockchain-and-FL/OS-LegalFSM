pragma solidity ^0.8.0;

contract LicensingAgreement {

    enum State { draft, pending_conditions, awaiting_supply_agreement, awaiting_fda_acceptance, final_verify, active, terminated, violated }

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public fdaDeadline;
    uint256 public royaltyRate; // Stored as basis points (e.g., 15% = 1500)
    uint256 public netSalesRoyaltyFloor;
    uint256 public calculationInterval;

    address public licenseOwnership;

    uint256 public terminationNoticePeriod;
    uint256 constant private SECONDS_IN_DAY = 86400;




    bool public supplyAgreementSigned;
    bool public fdaApplicationAccepted;

    uint256 public royalty;
    uint256 public executionDate;
    uint256 public effectiveDate;
    uint256 public endDate;
    uint256 public nextCalculationDate;

    uint256 public salesAmount;

    State public currentState;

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
    event breach_contract(string breachReason, uint256 damageFee);
    event enforce_exclusivity();
    event make_payment();


    constructor(address payable _partyA, address payable _partyB) {
        partyA.name = "Aucta Pharmaceuticals, Inc.";
        partyB.name = "Eton Pharmaceuticals, Inc.";
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;

        fdaDeadline = timestampToDate("2019-09-02");
        royaltyRate = 1500; // 15%
        netSalesRoyaltyFloor = 15000 * 10**18; // Assuming 18 decimals for wei
        calculationInterval = 120 * SECONDS_IN_DAY ;
        licenseOwnership = partyB.wallet;
        terminationNoticePeriod = 180 * SECONDS_IN_DAY;

        currentState = State.draft;
    }


    function timestampToDate(string memory _date) internal pure returns (uint timestamp) {
        bytes memory strBytes = bytes(_date);
         require(strBytes.length == 10, "Invalid date format");
         uint year = uint(uint8(strBytes[0])) * 1000 + uint(uint8(strBytes[1])) * 100 + uint(uint8(strBytes[2])) * 10 + uint(uint8(strBytes[3]));
         uint month = uint(uint8(strBytes[5])) * 10 + uint(uint8(strBytes[6]));
         uint day = uint(uint8(strBytes[8])) * 10 + uint(uint8(strBytes[9]));
        return timestampFromDate(year, month, day);
    }
    function timestampFromDate(uint year, uint month, uint day) internal pure returns (uint timestamp) {
        return uint((year - 1970) * 31536000 + (month -1 ) * 2592000 + (day -1) * 86400);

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
           emit StateTransition(State.pending_conditions, State.awaiting_supply_agreement);
        emit pending_condition1();
    }

    function pendingCondition2() public {
        require(currentState == State.pending_conditions, "Invalid state transition.");
           currentState = State.awaiting_fda_acceptance;
        emit pending_condition2();
           emit StateTransition(State.pending_conditions, State.awaiting_fda_acceptance);
    }

    function signSupplyAgreement() public {
        require(currentState == State.awaiting_supply_agreement, "Invalid state transition.");
        require(block.timestamp <= executionDate + 45 * SECONDS_IN_DAY, "Time limit exceeded for signing supply agreement.");

        supplyAgreementSigned = true;
           currentState = State.final_verify;
           emit StateTransition(State.awaiting_supply_agreement, State.final_verify);
        emit sign_supply_agreement();

    }

    function acceptFdaApplication() public {
        require(currentState == State.awaiting_fda_acceptance, "Invalid state transition.");
        require(block.timestamp <= fdaDeadline, "FDA deadline passed.");

        fdaApplicationAccepted = true;
           currentState = State.final_verify;
           emit StateTransition(State.awaiting_fda_acceptance, State.final_verify);
        emit accept_fda_application();

    }

    function finalizeConditions() public {
        require(currentState == State.final_verify, "Invalid state transition.");
        require(supplyAgreementSigned && fdaApplicationAccepted, "Conditions not met.");
        effectiveDate = block.timestamp;
         nextCalculationDate = block.timestamp + calculationInterval;
           currentState = State.active;
           emit StateTransition(State.final_verify, State.active);

        emit finalize_conditions();
    }


    function safeTransfer(address payable _to, uint256 _amount) internal {
         (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

    function periodicCalculateRoyalty(uint256 _salesAmount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(_salesAmount > netSalesRoyaltyFloor, "Sales amount is below the floor.");
         salesAmount = _salesAmount;

        royalty = (salesAmount * royaltyRate) / 10000;
         safeTransfer(payable(partyB.wallet), royalty);

        nextCalculationDate = block.timestamp + calculationInterval;


        emit periodic_calculate_royalty();
    }

    function terminateContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp >= effectiveDate + terminationNoticePeriod, "Termination notice period not met.");   
        endDate = block.timestamp;
           currentState = State.terminated;
           emit StateTransition(State.active, State.terminated);
        emit terminate_contract();
    }




 function contractExpiration() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate, "Contract has not expired.");

        licenseOwnership = partyA.wallet;
        endDate = block.timestamp;
           currentState = State.terminated;
           emit StateTransition(State.active, State.terminated);
        emit contract_expiration();
    }


    function breachContract(bool breachFlag, string memory breachReason, uint256 damage_fee) public {
          require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
       require(breachFlag == true, "No breach detected");

        // damage_fee = _damage_fee; No need for assignment, it will be set during function call

        licenseOwnership = partyA.wallet;

           currentState = State.terminated;
           emit StateTransition(State.active, State.terminated);
        endDate = block.timestamp;


        emit breach_contract(breachReason, damage_fee);
    }

    function enforceExclusivity(uint256 developedProducts) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(block.timestamp <= endDate + 2 * 365 * SECONDS_IN_DAY, "Time limit exceeded for exclusivity enforcement.");
        require(developedProducts > 2, "Not enough developed products.");

           currentState = State.violated;
           emit StateTransition(State.terminated, State.violated);
        emit enforce_exclusivity();

    }
}
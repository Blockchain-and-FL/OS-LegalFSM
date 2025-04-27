pragma solidity ^0.8.0;

contract LicensingAgreement {

    address public partyA;
    address public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint256 public fdaDeadline;
    uint256 public royaltyRate; // Represented as basis points (e.g., 15% = 1500)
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
    

    enum State { Draft, PendingConditions, AwaitingSupplyAgreement, AwaitingFDAAcceptance, FinalVerify, Active, Terminated, Violated }
    State public currentState;

    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        partyAName = "Aucta Pharmaceuticals, Inc.";
        partyBName = "Eton Pharmaceuticals, Inc.";
        fdaDeadline = 1567449600; // "2019-09-02"
        royaltyRate = 1500; // 15%
        netSalesRoyaltyFloor = 15000 * 10**18; // Assuming 18 decimals
        calculationInterval = 120 * 24 * 3600;
        licenseOwnership = partyB;
        terminationNoticePeriod = 180 * 24 * 3600;
        currentState = State.Draft;
    }

    event StateChanged(State newState);
    event ContractSigned(address party);
    event PendingConditionMet(uint8 condition);
    event SupplyAgreementSigned();
    event FDAApplicationAccepted();
    event ConditionsFinalized();
    event RoyaltyCalculated(uint256 amount);
    event ContractTerminated(string reason);
    event BreachRecorded(string reason, uint256 damageFee);
    event ExclusivityEnforced();


    modifier onlyParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only parties can call this function.");
        _;
    }


    function signContract() external onlyParty {
        require(currentState == State.Draft, "Contract is not in Draft state.");

        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        emit ContractSigned(msg.sender);

        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            currentState = State.PendingConditions;
            emit StateChanged(currentState);
        }
    }

    function meetPendingCondition(uint8 _condition) external onlyParty {
        require(currentState == State.PendingConditions, "Contract is not in Pending Conditions state.");

        if (_condition == 1) {
            currentState = State.AwaitingSupplyAgreement;
            emit PendingConditionMet(1);
        } else if (_condition == 2) {
            currentState = State.AwaitingFDAAcceptance;
            emit PendingConditionMet(2);
        }
         emit StateChanged(currentState);
    }


    function signSupplyAgreement() external onlyParty {
        require(currentState == State.AwaitingSupplyAgreement, "Contract is not in Awaiting Supply Agreement state.");
        require(block.timestamp <= executionDate + 45 * 24 * 3600, "Supply agreement deadline passed.");

        supplyAgreementSigned = true;
        currentState = State.FinalVerify;
        emit SupplyAgreementSigned();
        emit StateChanged(currentState);

    }

    function acceptFDAApplication() external onlyParty {
        require(currentState == State.AwaitingFDAAcceptance, "Contract is not in Awaiting FDA Acceptance state.");
        require(block.timestamp <= fdaDeadline, "FDA deadline passed.");

        fdaApplicationAccepted = true;
        currentState = State.FinalVerify;
        emit FDAApplicationAccepted();
        emit StateChanged(currentState);
    }

    function finalizeConditions() external onlyParty {
        require(currentState == State.FinalVerify, "Contract is not in Final Verify state.");
        require(supplyAgreementSigned && fdaApplicationAccepted, "Conditions not met.");

        effectiveDate = block.timestamp;
        currentState = State.Active;
        emit ConditionsFinalized();
        emit StateChanged(currentState);
    }

    function calculateRoyalty(uint256 _salesAmount) external onlyParty {
        require(currentState == State.Active, "Contract is not in Active state.");
        require(_salesAmount > netSalesRoyaltyFloor, "Sales amount is below the floor.");
        require(block.timestamp <= nextCalculationDate || nextCalculationDate == 0 , "Next calculation date not reached.");

        royalty = (_salesAmount * royaltyRate) / 10000;
        // Placeholder for transfer logic (replace with actual transfer mechanism)
        // Assuming partyB receives royalty
        // payable(partyB).transfer(royalty); 
        nextCalculationDate = block.timestamp + calculationInterval;
        emit RoyaltyCalculated(royalty);
    }

    function terminateContract() external onlyParty {
        require(currentState == State.Active, "Contract is not in Active state.");
        require(msg.sender == partyB, "Only party B can terminate.");
        require(block.timestamp > effectiveDate + terminationNoticePeriod, "Termination notice period not met.");

        endDate = block.timestamp;
        currentState = State.Terminated;
        emit ContractTerminated("Termination by party B");
        emit StateChanged(currentState);
    }


    function contractExpiration() external onlyParty {
         require(currentState == State.Active, "Contract is not in Active state.");
         require(block.timestamp > endDate, "Contract has not expired");

         licenseOwnership = partyA;
         endDate = block.timestamp;
        currentState = State.Terminated;
        emit ContractTerminated("Contract Expiration");

        emit StateChanged(currentState);
    }


    function breachContract(bool _breachFlag, string memory _breachReason, uint256 _damageFee) external onlyParty {
        require(currentState == State.Active, "Contract is not in Active state.");
        require(_breachFlag, "Breach flag not set.");


        // Placeholder for damage fee logic
        // Assuming damage fee is recorded and handled externally. 

        licenseOwnership = partyA;
        endDate = block.timestamp;
        currentState = State.Terminated;
        emit BreachRecorded(_breachReason,_damageFee);
        emit ContractTerminated("Breach of Contract");
        emit StateChanged(currentState);

    }



    function enforceExclusivity(uint256 _developedProducts) external onlyParty {
        require(currentState == State.Terminated, "Contract is not in Terminated state.");
        require(block.timestamp <= endDate + 2 * 365 * 24 * 3600, "Enforcement period expired.");
        require(_developedProducts > 2, "Not enough developed products to trigger violation.");

        currentState = State.Violated;
        emit ExclusivityEnforced();
        emit StateChanged(currentState);

    }
}
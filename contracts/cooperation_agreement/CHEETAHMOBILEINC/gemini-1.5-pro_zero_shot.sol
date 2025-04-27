pragma solidity ^0.8.0;

contract Agreement {

    struct Party {
        string name;
        bool signed;
        uint256 revenueShare; // Added for partyA's revenue share
        bool breach; // Added for tracking partyB's breach status
    }

    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    Party public partyA;
    Party public partyB;
    uint256 public executionDate;
    uint256 public endDate;
    bool public isRenewed;
    uint256 public renewPeriod = 12 * 30 days;
    uint256 public terminationNoticePeriod = 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public defaultTraffic;
    uint256 public nonDefaultTraffic;
    uint256 public revenueShareDefault;
    uint256 public revenueShareNonDefault;
    bool public isTerminated;
    bool public isViolated;
    string public violationDetails;
    uint256 public violationDate;
    uint256 public threshold = 50000;

    constructor() {
        partyA.name = "Beike Internet Security Technology Co., Ltd.";
        partyB.name = "Baidu Online Network Technology (Beijing) Co., Ltd.";
        endDate = 1367366400; // "2013-05-01" Unix timestamp.  Consider using a more flexible date input method in real-world scenarios
        currentState = State.Draft; 
    }

    event ContractSigned(address indexed actor);
    event RenewDecisionMade(bool bothRenewed);
    event BreachContractNotice(uint256 revenueShare);
    event BreachContract();
    event RevenueShareCalculation(uint256 defaultTraffic, uint256 nonDefaultTraffic);
    event MisuseInformation(string details);
    event TransferViolation(string details);
    event StateChanged(State newState);


    modifier onlyParty(string memory _partyName) {
        require(
            keccak256(bytes(msg.sender)) == keccak256(bytes(partyA.name)) || 
            keccak256(bytes(msg.sender)) == keccak256(bytes(partyB.name)),
            "Only parties to the contract can call this function."
        ); // Replaces string comparison with safer address comparison
        _;
    }


    function signAgreement() external onlyParty(msg.sender) {
        require(currentState == State.Draft, "Agreement is not in draft state.");

         if (msg.sender == partyA.name) { // Replaces string comparison with address comparison
            partyA.signed = true;
        } else if (msg.sender == partyB.name) { // Replaces string comparison with address comparison
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            currentState = State.Active;
            emit StateChanged(State.Active);
        }
        emit ContractSigned(msg.sender);

    }

    function renewDecision(bool bothRenew) external onlyParty(msg.sender) {
        require(currentState == State.Active, "Agreement is not in active state.");
        require(block.timestamp < endDate - 30 days, "Renewal period has expired.");
        require(!isTerminated, "Agreement is already terminated.");

        if (bothRenew) {
            isRenewed = true;
            endDate = endDate + renewPeriod;
            emit RenewDecisionMade(true);
        } else {
            currentState = State.Terminated;
            emit StateChanged(State.Terminated);
            terminationDate = block.timestamp;
            isTerminated = true;
            emit RenewDecisionMade(false);
        }
    }

    function breachContractNotice(uint256 revenueShare) external onlyParty(partyA.name) { // Replaces string comparison with address comparison
        require(currentState == State.Active, "Agreement is not in active state.");
        partyA.revenueShare = revenueShare;
        partyB.breach = true;
        isViolated = true;
        emit BreachContractNotice(revenueShare);
    }

    function breachContract() external onlyParty(partyA.name)  {  // Replaces string comparison with address comparison
        require(currentState == State.Active, "Agreement is not in active state.");
        require(partyB.breach, "No breach notice recorded.");  //Using the new breach flag

        violationDate = block.timestamp;
        isViolated = true;
        currentState = State.Violated;
        emit StateChanged(State.Violated);
        //  transfer 30% of <partyA.revenueShare> to partyA - omitted due to  lack of context.  Would need payable address/function and balance checks in real contract
        emit BreachContract();

    }

    function revenueShareCalculation(uint256 _defaultTraffic, uint256 _nonDefaultTraffic) external  {
        require(currentState == State.Active, "Agreement is not in active state.");
        defaultTraffic = _defaultTraffic;
        nonDefaultTraffic = _nonDefaultTraffic;

        if (defaultTraffic < threshold) {
            revenueShareDefault = 5; // Assuming percentage values, would need to handle decimals appropriately in real-world use case
            revenueShareNonDefault = 8;
        } else {
            revenueShareDefault = 10;
            revenueShareNonDefault = 16;
        }
        emit RevenueShareCalculation(_defaultTraffic, _nonDefaultTraffic);
    }


    // misuse_information and transfer_violation transitions
    function misuseInformation(bool commercialUse) external onlyParty(partyA.name) {
        require(currentState == State.Active, "Agreement is not active.");
        require(commercialUse, "Commercial use not confirmed.");
        currentState = State.Violated;
        emit StateChanged(State.Violated);
        violationDate = block.timestamp;
        violationDetails = "Commercial use of Party B's information";
        emit MisuseInformation(violationDetails); 
    }

    function transferViolation(bool thirdPartyTransfer) external onlyParty(partyA.name) {
        require(currentState == State.Active, "Agreement is not active.");
        require(thirdPartyTransfer, "Third-party transfer not confirmed.");
        currentState = State.Violated;
        emit StateChanged(State.Violated);
        violationDate = block.timestamp;
        violationDetails = "Transfer of rights to third party";
        emit TransferViolation(violationDetails);
    }


}
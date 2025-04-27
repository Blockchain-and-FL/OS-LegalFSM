pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        bool signedAgreement;
    }

    Party public partyA;
    Party public partyB;

    uint public executionDate;
    uint public endDate;
    bool public isRenewed;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public defaultTraffic;
    uint public nonDefaultTraffic;
    uint public revenueShareDefault;
    uint public revenueShareNonDefault;
    uint public threshold;
    bool public isTerminated;
    bool public isViolated;
    string public violationDetails;
    uint public violationDate;

    event AgreementSigned(string actor);
    event RenewDecision(bool isRenewed);
    event ContractBreached(uint breachDate, bool isViolated, uint revenueShare);
    event RevenueShareCalculated(uint defaultTraffic, uint nonDefaultTraffic, uint revenueShareDefault, uint revenueShareNonDefault);
    event MisuseDetected(string violationDetails);
    event TransferViolation(string violationDetails);

    constructor() {
        partyA = Party("Beike Internet Security Technology Co., Ltd.", false);
        partyB = Party("Baidu Online Network Technology (Beijing) Co., Ltd.", false);
        executionDate = 0;
        endDate = block.timestamp + 730 days; // Initialized with 2 years from deployment
        isRenewed = false;
        renewPeriod = 12 * 30 days;
        terminationNoticePeriod = 30 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        defaultTraffic = 0;
        nonDefaultTraffic = 0;
        revenueShareDefault = 0;
        revenueShareNonDefault = 0;
        threshold = 50000;
        isTerminated = false;
        isViolated = false;
        violationDetails = "";
        violationDate = 0;
        currentState = State.Draft;
    }

    modifier onlyInState(State state) {
        require(currentState == state, "Operation not allowed in this state");
        _;
    }

    modifier notTerminated() {
        require(!isTerminated, "Contract is terminated");
        _;
    }

    // Sign agreement
    function signAgreement(string memory actorName) public onlyInState(State.Draft) {
        if (keccak256(bytes(actorName)) == keccak256(bytes(partyA.name))) {
            partyA.signedAgreement = true;
        } else if (keccak256(bytes(actorName)) == keccak256(bytes(partyB.name))) {
            partyB.signedAgreement = true;
        }
        
        if (partyA.signedAgreement && partyB.signedAgreement) {
            executionDate = block.timestamp;
            currentState = State.Active;
            emit AgreementSigned(actorName);
        }
    }

    // Renew decision
    function renewDecision(bool bothRenewDecision) public onlyInState(State.Active) notTerminated {
        require(block.timestamp <= endDate - terminationNoticePeriod, "Too late to renew");

        if (bothRenewDecision) {
            isRenewed = true;
            endDate += renewPeriod;
            emit RenewDecision(true);
        } else {
            terminationDate = block.timestamp;
            isTerminated = true;
            currentState = State.Terminated;
            emit RenewDecision(false);
        }
    }

    // Breach contract notice
    function breachContractNotice(uint revenueShare) public onlyInState(State.Active) {
        require(keccak256(bytes(msg.sender)) == keccak256(bytes(partyA.name)), "Only Party A can call this function");
        partyA.revenueShare = revenueShare;
        uint breachDate = block.timestamp;
        isViolated = true;
        emit ContractBreached(breachDate, isViolated, partyA.revenueShare);
    }

    // Handle breach contract
    function breachContract() public onlyInState(State.Active) {
        require(keccak256(bytes(msg.sender)) == keccak256(bytes(partyA.name)), "Only Party A can call this function");
        require(isViolated, "Violation must be recognized");
        uint amount = partyA.revenueShare * 30 / 100;
        (bool sent, ) = payable(msg.sender).call{value: amount}("");
        require(sent, "Failed to send Ether");
        violationDate = block.timestamp;
        currentState = State.Violated;
    }

    // Calculate revenue share
    function revenueShareCalculation(uint defaultTraffic, uint nonDefaultTraffic) public onlyInState(State.Active) {
        if (defaultTraffic < threshold) {
            revenueShareDefault = 5;
            revenueShareNonDefault = 8;
        } else {
            revenueShareDefault = 10;
            revenueShareNonDefault = 16;
        }
        emit RevenueShareCalculated(defaultTraffic, nonDefaultTraffic, revenueShareDefault, revenueShareNonDefault);
    }

    // Misuse of information
    function misuseInformation(bool commercialUse) public onlyInState(State.Active) {
        require(commercialUse, "Commercial use must be true");
        require(keccak256(bytes(msg.sender)) == keccak256(bytes(partyA.name)), "Only Party A can call this function");
        violationDate = block.timestamp;
        violationDetails = "Commercial use of Party B's information";
        currentState = State.Violated;
        emit MisuseDetected(violationDetails);
    }

    // Transfer of violation
    function transferViolation(bool thirdPartyTransfer) public onlyInState(State.Active) {
        require(thirdPartyTransfer, "Third party transfer must be true");
        require(keccak256(bytes(msg.sender)) == keccak256(bytes(partyA.name)), "Only Party A can call this function");
        violationDate = block.timestamp;
        violationDetails = "Transfer of rights to third party";
        currentState = State.Violated;
        emit TransferViolation(violationDetails);
    }
}
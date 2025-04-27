pragma solidity ^0.8.0;

contract ContractAgreement {

    struct Party {
        string name;
        bool signed;
        uint256 revenue; // Added revenue tracking for each party
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public effectivePeriod;
    bool public isRenewed;
    uint256 public renewPeriod;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    string public violationDetails;
    uint256 public violationDate;
    bool public competitorAdvertisement;
    bool public transferRequest;
    bool public transferApproval;
    uint256 public performanceBond;
    uint256 public violationCount;
    uint256 public totalRevenue;
    uint256 public badDebtRate; // Should be percentage represented as an integer (e.g., 5 for 5%)
    uint256 public feeCollectionRate; // Should be percentage represented as an integer (e.g., 10 for 10%)
    uint256 public loss;
    bool public partyBExitGracePeriodStatus;  // Renamed for clarity
    bool public partyBNotifyChange; // Renamed for clarity

    enum State { Draft, Active, Expired, Terminated, Violated }
    State public currentState;

    constructor() {
        partyA.name = "Dazzle Interactive Network Technologies Co., Ltd.";
        partyB.name = "Shenzhen iDreamSky Technology Co., Ltd.";
        effectivePeriod = 365 days;
        renewPeriod = 365 days;
        terminationNoticePeriod = 30 days;
        currentState = State.Draft;
    }


    event ContractSigned(address indexed by_);
    event ContractRenewed(bool renewed);
    event BreachAdvertisement(address indexed by_);
    event BusinessChangeNotification();
    event TransferContract(address indexed by_);
    event RevenueSettlement(address indexed by_);
    event BreachContract(address indexed by_);
    event StateChanged(State newState);


    modifier onlyParty(string memory _partyName) {
        require(msg.sender == address(this) || (msg.sender == tx.origin && (keccak256(bytes(_partyName)) == keccak256(bytes(partyA.name)) || keccak256(bytes(_partyName)) == keccak256(bytes(partyB.name)))), "Unauthorized");
        _;
    }

    function signAgreement() external onlyParty(msg.sender == tx.origin ? string(abi.encodePacked(msg.sender)) : "") { // Either party can call
        require(currentState == State.Draft, "Invalid state");

        if (keccak256(bytes(msg.sender == tx.origin ? string(abi.encodePacked(msg.sender)) : "")) == keccak256(bytes(partyA.name))) {
            partyA.signed = true;
        } else if (keccak256(bytes(msg.sender == tx.origin ? string(abi.encodePacked(msg.sender)) : "")) == keccak256(bytes(partyB.name))) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit StateChanged(currentState);
        }
        emit ContractSigned(msg.sender);
    }



    function contractRenewalCheck(bool renewDecision) external onlyParty("")  { 
        require(currentState == State.Active && block.timestamp < endDate && !isTerminated && !isRenewed, "Invalid state or conditions");

        if (renewDecision) {
            isRenewed = true;
            endDate = endDate + renewPeriod;
            emit ContractRenewed(true);
        } else {
            currentState = State.Expired;
            emit StateChanged(currentState);
            terminationDate = block.timestamp;
            isTerminated = true;

        }
    }


    function breachAdvertisement(bool _competitorAdvertisement) external onlyParty("") {
        require(currentState == State.Active && _competitorAdvertisement, "Invalid state or condition");
        currentState = State.Violated;
        emit StateChanged(currentState);
        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        emit BreachAdvertisement(msg.sender);
    }


    function businessChangeNotification(bool businessChange) external onlyParty(partyB.name) {
        require(currentState == State.Active && businessChange, "Invalid state or condition");

        partyBNotifyChange = true;
        partyBExitGracePeriodStatus = true;
        emit BusinessChangeNotification();
    }


    function transferContract(bool _transferRequest, bool _transferApproval, uint256 _loss) external onlyParty(partyB.name) {
        require(currentState == State.Active && _transferRequest && !_transferApproval, "Invalid state or conditions");
        violationDate = block.timestamp;
        violationDetails = "Transfer without Party A's consent";
        isTerminated = true;
        payable(address(uint160(bytes20(keccak256(bytes(partyA.name)))))) // Convert partyA.name to a payable address, using a placeholder method.
.transfer(_loss); // Requires proper conversion with your actual method in a real application.

        emit TransferContract(msg.sender);
    }


    function revenueSettlement(uint256 _totalRevenue, uint256 _badDebtRate, uint256 _feeCollectionRate) external onlyParty(partyA.name) {
        require(currentState == State.Active && _totalRevenue > 0, "Invalid state or condition");

        if (_feeCollectionRate > 15) {
            _feeCollectionRate = 15;
        }

        partyB.revenue = _totalRevenue * (100 - _badDebtRate - _feeCollectionRate) * 70 / 10000;  // Percentage calculation
        partyA.revenue = _totalRevenue * (100 - _badDebtRate - _feeCollectionRate) * 30 / 10000;  // Percentage calculation
        emit RevenueSettlement(msg.sender);
    }

    function breachContract(bool violationOccurred) external onlyParty(partyB.name) {
        require(currentState == State.Active && violationOccurred, "Invalid state or condition");
        currentState = State.Violated;
        emit StateChanged(currentState);
        violationDetails = "Contract breach";
        performanceBond += 5000;
        violationCount++;



        if (violationCount >= 3) {
            isTerminated = true;
            terminationDate = block.timestamp;
            payable(address(uint160(bytes20(keccak256(bytes(partyA.name)))))) // Convert partyA.name to a payable address. Replace with actual conversion in your application.
            .transfer(performanceBond); // Ensure partyA.name can receive funds.

        }
        emit BreachContract(msg.sender);
    }


}
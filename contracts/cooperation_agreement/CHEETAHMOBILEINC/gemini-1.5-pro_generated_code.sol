pragma solidity ^0.8.0;

enum State { draft, active, terminated, violated }

contract RevenueSharingAgreement {

    address payable public partyA;
    address payable public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint256 public executionDate;
    uint256 public endDate;
    bool public isRenewed;
    uint256 public renewPeriod = 12 * 30 days;
    uint256 public terminationNoticePeriod = 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public defaultTraffic;
    uint256 public nonDefaultTraffic;
    uint256 public partyARevenueShare;
    uint256 public revenueShareDefault;
    uint256 public revenueShareNonDefault;
    bool public isTerminated;
    bool public isViolated;
    string public violationDetails;
    uint256 public violationDate;
    uint256 public threshold = 50000;
    bool private partyBBreach; // Internal breach flag
    State public currentState;



    constructor(address payable _partyA, address payable _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        partyAName = "Beike Internet Security Technology Co., Ltd.";
        partyBName = "Baidu Online Network Technology (Beijing) Co., Ltd.";
        endDate = 1367366400; //"2013-05-01" converted to unix timestamp
        currentState = State.draft;
    }

    event StateTransition(State from, State to);
    event sign_agreement();
    event renew_decision();
    event breach_contract_notice();
    event breach_contract();
    event revenue_share_calculation();
    event misuse_information();
    event transfer_violation();



    modifier onlyPartyA() {
        require(msg.sender == partyA, "Unauthorized party.");
        _;
    }
    modifier onlyPartyB() {
        require(msg.sender == partyB, "Unauthorized party.");
        _;
    }

    modifier eitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        _;
    }


    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

    function signAgreement() eitherParty public {
        require(currentState == State.draft, "Invalid state transition.");

        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }

        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);

        }
        emit sign_agreement();
    }

    function renewDecision(bool bothRenewDecision) eitherParty public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate - 30 days, "Renewal period passed.");
        require(!isTerminated, "Contract already terminated.");

        if (bothRenewDecision) {
            isRenewed = true;
            endDate = endDate + renewPeriod;
        } else {
            currentState = State.terminated;
            terminationDate = block.timestamp;
            isTerminated = true;
            emit StateTransition(State.active, State.terminated);
        }
        emit renew_decision();
    }

    function breachContractNotice(uint256 revenueShare) onlyPartyA public {
        require(currentState == State.active, "Invalid state transition.");
        partyARevenueShare = revenueShare;
        partyBBreach = true;
        isViolated = true;
        emit breach_contract_notice();
    }


    function breachContract() onlyPartyA public {
        require(currentState == State.active, "Invalid state transition.");
        require(partyBBreach, "No breach notice recorded.");

        violationDate = block.timestamp;
        isViolated = true;
        safeTransfer(partyA, partyARevenueShare * 30 / 100);
        currentState = State.violated;
        emit breach_contract();
        emit StateTransition(State.active, State.violated);

    }

    function revenueShareCalculation(uint256 _defaultTraffic, uint256 _nonDefaultTraffic) public {
      require(currentState == State.active, "Invalid state transition.");

      defaultTraffic = _defaultTraffic;
      nonDefaultTraffic = _nonDefaultTraffic;


        if (defaultTraffic < threshold) {
            revenueShareDefault = 5;
            revenueShareNonDefault = 8;
        } else {
            revenueShareDefault = 10;
            revenueShareNonDefault = 16;
        }

        emit revenue_share_calculation();
    }


    function misuseInformation(bool commercialUse) onlyPartyA public {
        require(currentState == State.active, "Invalid state transition.");
        require(commercialUse, "Commercial use not confirmed.");

        violationDate = block.timestamp;
        violationDetails = "Commercial use of Party B's information";
        currentState = State.violated;
        emit misuse_information();
        emit StateTransition(State.active, State.violated);

    }


    function transferViolation(bool thirdPartyTransfer) onlyPartyA public {
        require(currentState == State.active, "Invalid state transition.");
        require(thirdPartyTransfer, "Third party transfer not confirmed.");

        violationDate = block.timestamp;
        violationDetails = "Transfer of rights to third party";
        currentState = State.violated;
        emit transfer_violation();
        emit StateTransition(State.active, State.violated);


    }
}
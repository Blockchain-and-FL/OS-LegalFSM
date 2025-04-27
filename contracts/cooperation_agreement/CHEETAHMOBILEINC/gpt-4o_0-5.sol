// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
        bool breach;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    bool public isRenewed;
    uint256 public renewPeriod;
    uint256 public terminationNoticePeriod;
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
    uint256 public threshold;

    event StateTransition(State from, State to);
    event SignAgreement();
    event RenewDecision();
    event BreachContractNotice();
    event BreachContract();
    event RevenueShareCalculation();
    event MisuseInformation();
    event TransferViolation();

    constructor(address partyAWallet, address partyBWallet) {
        partyA = Party("Beike Internet Security Technology Co., Ltd.", partyAWallet, false, false);
        partyB = Party("Baidu Online Network Technology (Beijing) Co., Ltd.", partyBWallet, false, false);
        executionDate = 1367366400; // 2013-05-01
        endDate = 1430352000; // 2015-04-30
        isRenewed = false;
        renewPeriod = 12 * 30 days;
        terminationNoticePeriod = 30 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        defaultTraffic = 0;
        nonDefaultTraffic = 0;
        partyARevenueShare = 0;
        revenueShareDefault = 0;
        revenueShareNonDefault = 0;
        isTerminated = false;
        isViolated = false;
        violationDetails = "";
        violationDate = 0;
        threshold = 50000;
        currentState = State.Draft;
    }

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit SignAgreement();
    }

    function renewDecision(bool bothRenewDecision) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate - 30 days, "Renewal period passed.");
        require(!isTerminated, "Contract is terminated.");

        if (bothRenewDecision) {
            isRenewed = true;
            endDate += renewPeriod;
        } else {
            currentState = State.Terminated;
            terminationDate = block.timestamp;
            isTerminated = true;
            emit StateTransition(State.Active, State.Terminated);
        }
        emit RenewDecision();
    }

    function breachContractNotice(uint256 revenueShare) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");

        partyARevenueShare = revenueShare;
        partyB.breach = true;
        isViolated = true;
        emit BreachContractNotice();
    }

    function breachContract() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(partyB.breach, "No breach reported.");

        violationDate = block.timestamp;
        isViolated = true;
        uint256 penaltyAmount = (partyARevenueShare * 30) / 100;
        payable(partyA.wallet).transfer(penaltyAmount);
        currentState = State.Violated;
        emit BreachContract();
        emit StateTransition(State.Active, State.Violated);
    }

    function revenueShareCalculation(uint256 _defaultTraffic, uint256 _nonDefaultTraffic) public {
        require(currentState == State.Active, "Invalid state transition.");

        defaultTraffic = _defaultTraffic;
        nonDefaultTraffic = _nonDefaultTraffic;

        if (defaultTraffic < threshold) {
            revenueShareDefault = 5;
            revenueShareNonDefault = 8;
        } else {
            revenueShareDefault = 10;
            revenueShareNonDefault = 16;
        }
        emit RevenueShareCalculation();
    }

    function misuseInformation(bool commercialUse) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(commercialUse, "No commercial use detected.");

        violationDate = block.timestamp;
        violationDetails = "Commercial use of Party B's information";
        currentState = State.Violated;
        emit MisuseInformation();
        emit StateTransition(State.Active, State.Violated);
    }

    function transferViolation(bool thirdPartyTransfer) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(thirdPartyTransfer, "No third-party transfer detected.");

        violationDate = block.timestamp;
        violationDetails = "Transfer of rights to third party";
        currentState = State.Violated;
        emit TransferViolation();
        emit StateTransition(State.Active, State.Violated);
    }
}
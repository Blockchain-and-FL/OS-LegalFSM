// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
        bool breach;
        uint revenueShare;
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
    bool public isTerminated;
    bool public isViolated;
    string public violationDetails;
    uint public violationDate;
    uint public threshold;

    event AgreementSigned();
    event StateTransition(State from, State to);
    event RenewalDecision();
    event BreachContractNotice();
    event BreachContract();
    event RevenueShareCalculation();
    event MisuseInformation();
    event TransferViolation();

    modifier onlyEitherParty() {
        require(
            msg.sender == partyA.wallet || msg.sender == partyB.wallet,
            "Unauthorized party."
        );
        _;
    }
    
    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party("Beike Internet Security Technology Co., Ltd.", _partyAWallet, false, false, 0);
        partyB = Party("Baidu Online Network Technology (Beijing) Co., Ltd.", _partyBWallet, false, false, 0);

        executionDate = 1367366400; // 2013-05-01
        endDate = 1430351999; // 2015-04-30
        isRenewed = false;
        renewPeriod = 12 * 30 days;
        terminationNoticePeriod = 30 days;
        currentState = State.Draft;
        threshold = 50000;
        isTerminated = false;
        isViolated = false;
    }

    function signAgreement() public onlyEitherParty {
        require(currentState == State.Draft, "Invalid state transition.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            currentState = State.Active;
            emit AgreementSigned();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function renewDecision(bool bothRenewDecision) public onlyEitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate - 30 days, "Renewal period passed.");
        require(!isTerminated, "Contract has been terminated.");

        if (bothRenewDecision) {
            isRenewed = true;
            endDate += renewPeriod;
        } else {
            currentState = State.Terminated;
            terminationDate = block.timestamp;
            isTerminated = true;
            emit StateTransition(State.Active, State.Terminated);
        }
        emit RenewalDecision();
    }

    function breachContractNotice(uint revenueShare) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized action.");

        partyA.revenueShare = revenueShare;
        partyB.breach = true;
        isViolated = true;
        emit BreachContractNotice();
    }

    function breachContract() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized action.");
        require(partyB.breach, "No breach by Party B.");

        violationDate = block.timestamp;
        isViolated = true;
        uint penaltyAmount = (partyA.revenueShare * 30) / 100;
        payable(partyA.wallet).transfer(penaltyAmount);
        currentState = State.Violated;
        emit BreachContract();
        emit StateTransition(State.Active, State.Violated);
    }

    function revenueShareCalculation(uint _defaultTraffic, uint _nonDefaultTraffic) public {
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
        require(msg.sender == partyA.wallet, "Unauthorized action.");
        require(commercialUse, "Commercial use guard failed.");

        violationDate = block.timestamp;
        violationDetails = "Commercial use of Party B's information";
        currentState = State.Violated;
        emit MisuseInformation();
        emit StateTransition(State.Active, State.Violated);
    }

    function transferViolation(bool thirdPartyTransfer) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized action.");
        require(thirdPartyTransfer, "Third party transfer guard failed.");

        violationDate = block.timestamp;
        violationDetails = "Transfer of rights to third party";
        currentState = State.Violated;
        emit TransferViolation();
        emit StateTransition(State.Active, State.Violated);
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMAgreement {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
        bool breach;
    }

    Party public partyA = Party("Beike Internet Security Technology Co., Ltd.", 0x123...abc, false, false);
    Party public partyB = Party("Baidu Online Network Technology (Beijing) Co., Ltd.", 0x456...def, false, false);

    uint256 public executionDate;
    uint256 public endDate = 1640995199; // 2015-04-30 in Unix timestamp
    bool public isRenewed = false;
    uint256 public renewPeriod = 12 * 30 days;
    uint256 public terminationNoticePeriod = 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public defaultTraffic = 0;
    uint256 public nonDefaultTraffic = 0;
    uint256 public partyA_revenueShare = 0;
    uint256 public revenueShareDefault = 0;
    uint256 public revenueShareNonDefault = 0;
    bool public isTerminated = false;
    bool public isViolated = false;
    string public violationDetails;
    uint256 public violationDate;
    uint256 public threshold = 50000;

    event StateTransition(State from, State to);
    event SignAgreement();
    event RenewDecision();
    event BreachContractNotice();
    event BreachContract();
    event RevenueShareCalculation();
    event MisuseInformation();
    event TransferViolation();

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() public {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        } else {
            revert("Unauthorized party.");
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

        emit SignAgreement();
    }

    function renewDecision(bool bothRenewDecision) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Renew decision past deadline.");
        require(!isTerminated, "Contract already terminated.");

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
        
        partyA_revenueShare = revenueShare;
        partyB.breach = true;
        isViolated = true;

        emit BreachContractNotice();
    }

    function breachContract() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(partyB.breach, "Party B has not breached.");
        
        violationDate = block.timestamp;
        isViolated = true;
        uint256 compensation = (partyA_revenueShare * 30) / 100;
        payable(partyA.wallet).transfer(compensation);

        currentState = State.Violated;
        emit BreachContract();
        emit StateTransition(State.Active, State.Violated);
    }

    function revenueShareCalculation(uint256 defaultTrafficCount, uint256 nonDefaultTrafficCount) public {
        require(currentState == State.Active, "Invalid state transition.");
        
        defaultTraffic = defaultTrafficCount;
        nonDefaultTraffic = nonDefaultTrafficCount;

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
        require(thirdPartyTransfer, "No transfer to third party detected.");

        violationDate = block.timestamp;
        violationDetails = "Transfer of rights to third party";

        currentState = State.Violated;
        emit TransferViolation();
        emit StateTransition(State.Active, State.Violated);
    }

    // Ensure safe transfer function without reentrancy attacks
    function safeTransfer(address payable recipient, uint256 amount) private {
        require(address(this).balance >= amount, "Insufficient balance for transfer");
        recipient.transfer(amount);
    }

    // Fallback and receive functions to accept ether
    receive() external payable {}
    fallback() external payable {}
}
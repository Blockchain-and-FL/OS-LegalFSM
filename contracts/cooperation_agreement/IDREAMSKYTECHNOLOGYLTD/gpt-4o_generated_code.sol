// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Expired, Terminated, Violated }
    State public currentState;
    
    struct Party {
        string name;
        address payable wallet;
        bool signed;
        bool notifyChange;
        bool exitGracePeriodStatus;
        uint revenue;
    }

    Party public partyA;
    Party public partyB;
    
    uint public executionDate;
    uint public effectivePeriod = 365 days;
    uint public renewPeriod = 365 days;
    uint public terminationNoticePeriod = 30 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated = false;
    bool public isRenewed = false;
    string public violationDetails;
    uint public violationDate;
    uint public performanceBond;
    uint public violationCount;
    uint public totalRevenue;
    uint public badDebtRate;
    uint public feeCollectionRate;
    uint public loss;
    bool public competitorAdvertisement;
    bool public transferRequest;
    bool public transferApproval;

    event StateTransition(State fromState, State toState);
    event ContractEvent(string eventDescription);

    constructor(address payable _partyA, address payable _partyB) {
        partyA = Party("Dazzle Interactive Network Technologies Co., Ltd.", _partyA, false, false, false, 0);
        partyB = Party("Shenzhen iDreamSky Technology Co., Ltd.", _partyB, false, false, false, 0);
        currentState = State.Draft;
    }
    
    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Unauthorized: Only Party A.");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized: Only Party B.");
        _;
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
            terminationNoticeDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

        emit ContractEvent("Agreement signed.");
    }

    function contractRenewalCheck(bool renewDecision) public {
        require(currentState == State.Active, "Invalid state for this operation.");
        require(block.timestamp <= terminationNoticeDate && !isTerminated && !isRenewed, "Renewal conditions not met.");
        
        if (renewDecision) {
            isRenewed = true;
            terminationNoticeDate += renewPeriod;
        } else {
            currentState = State.Expired;
            terminationDate = block.timestamp;
            isTerminated = true;
            emit StateTransition(State.Active, State.Expired);
        }

        emit ContractEvent("Contract renewal check.");
    }
    
    function breachAdvertisement(bool competitorAd) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(competitorAd, "No breach condition met.");
        
        currentState = State.Violated;
        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        
        emit StateTransition(State.Active, State.Violated);
        emit ContractEvent("Breach advertisement.");
    }

    function businessChangeNotification(bool businessChange) public onlyPartyB {
        require(currentState == State.Active, "Invalid state for this operation.");
        require(businessChange, "No business change detected.");
        
        partyB.notifyChange = true;
        partyB.exitGracePeriodStatus = true;
        
        emit ContractEvent("Business change notification.");
    }

    function transferContract(bool transferReq, bool transferAppr, uint _loss) public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(transferReq && !transferAppr, "Invalid transfer conditions.");
        
        violationDate = block.timestamp;
        violationDetails = "Transfer without Party A's consent";
        isTerminated = true;
        
        safeTransfer(partyA.wallet, _loss);
        
        emit ContractEvent("Transfer contract.");
    }

    function revenueSettlement(uint _totalRevenue, uint _badDebtRate, uint _feeCollectionRate) public onlyPartyA {
        require(currentState == State.Active, "Invalid state for this operation.");
        require(_totalRevenue > 0, "Total revenue must be greater than zero.");
        
        if (_feeCollectionRate > 15) {
            _feeCollectionRate = 15;
        }

        uint netRevenue = _totalRevenue * (100 - _badDebtRate - _feeCollectionRate) / 100;
        partyB.revenue = netRevenue * 70 / 100;
        partyA.revenue = netRevenue * 30 / 100;
        
        emit ContractEvent("Revenue settlement.");
    }
    
    function breachContract(bool violationOccurred) public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(violationOccurred, "No breach occurred.");
        
        currentState = State.Violated;
        violationDetails = "Contract breach";
        performanceBond += 5000;
        violationCount += 1;

        if (violationCount >= 3) {
            isTerminated = true;
            terminationDate = block.timestamp;
            safeTransfer(partyA.wallet, performanceBond);
        }
        
        emit ContractEvent("Breach contract.");
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        require(address(this).balance >= amount, "Insufficient balance.");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }

    receive() external payable {}
}
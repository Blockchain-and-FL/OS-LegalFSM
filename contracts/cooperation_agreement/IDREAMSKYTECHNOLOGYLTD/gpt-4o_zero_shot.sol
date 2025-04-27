// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    // State variables
    string public partyAName = "Dazzle Interactive Network Technologies Co., Ltd.";
    string public partyBName = "Shenzhen iDreamSky Technology Co., Ltd.";
    bool public partyASigned = false;
    bool public partyBSigned = false;
    uint256 public executionDate;
    uint256 public effectivePeriod = 365 days;
    bool public isRenewed = false;
    uint256 public renewPeriod = 365 days;
    uint256 public terminationNoticePeriod = 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated = false;
    string public violationDetails = "";
    uint256 public violationDate;
    bool public competitorAdvertisement = false;
    bool public transferRequest = false;
    bool public transferApproval = false;
    bool public transferApproval = false;
    uint256 public performanceBond = 0;
    uint256 public violationCount = 0;
    uint256 public totalRevenue = 0;
    uint256 public badDebtRate = 0;
    uint256 public feeCollectionRate = 0;
    uint256 public loss = 0;
    bool public partyBExitGracePeriodStatus = false;
    bool public partyBNotifyChange = false;
    uint256 public endDate;
    
    uint256 public partyARevenue = 0;
    uint256 public partyBRevenue = 0;
    
    enum State { Draft, Active, Expired, Terminated, Violated }
    State public currentState = State.Draft;
    
    // Events
    event Signed(string party);
    event ContractRenewal();
    event ContractTerminated();
    event BreachDetected(string details);
    event ChangeNotified();
    event TransferAttempted();
    event RevenueSettled(uint256 partyARevenue, uint256 partyBRevenue);

    // Modifiers for state checks
    modifier atState(State expectedState) {
        require(currentState == expectedState, "Invalid state.");
        _;
    }
    
    // Constructor function
    constructor() {
        currentState = State.Draft;
    }

    // Function to sign the agreement
    function signAgreement(string memory signingParty) public atState(State.Draft) {
        require(
            keccak256(abi.encodePacked(signingParty)) == keccak256(abi.encodePacked(partyAName)) ||
            keccak256(abi.encodePacked(signingParty)) == keccak256(abi.encodePacked(partyBName)),
            "Invalid signing party."
        );

        if (keccak256(abi.encodePacked(signingParty)) == keccak256(abi.encodePacked(partyAName))) {
            partyASigned = true;
        } 
        
        if (keccak256(abi.encodePacked(signingParty)) == keccak256(abi.encodePacked(partyBName))) {
            partyBSigned = true;
        }

        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit Signed(signingParty);
        }
    }
    
    // Function to check contract renewal
    function checkContractRenewal(bool renewDecision) public atState(State.Active) {
        require(block.timestamp < endDate && !isTerminated && !isRenewed, "Cannot renew.");
        if (renewDecision) {
            isRenewed = true;
            endDate += renewPeriod;
            emit ContractRenewal();
        } else {
            currentState = State.Expired;
            terminationDate = block.timestamp;
            isTerminated = true;
            emit ContractTerminated();
        }
    }
    
    // Function to handle breach advertisement events
    function breachAdvertisement(bool competitorAd) public atState(State.Active) {
        require(competitorAd, "No competitor advertisement breach.");
        
        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        currentState = State.Violated;
        emit BreachDetected(violationDetails);
    }
    
    // Function to notify business changes
    function notifyBusinessChange(bool businessChange) public atState(State.Active) {
        require(businessChange, "No business change to notify.");
        
        partyBNotifyChange = true;
        partyBExitGracePeriodStatus = true;
        emit ChangeNotified();
    }
    
    // Function to process contract transfer without approval
    function tryTransferContract(bool request, bool approval, uint256 lossAmount) public atState(State.Active) {
        require(request && !approval, "Cannot process transfer.");
        
        violationDate = block.timestamp;
        violationDetails = "Transfer without Party A's consent";
        isTerminated = true;
        currentState = State.Terminated;
        payable(msg.sender).transfer(lossAmount);
        emit TransferAttempted();
    }
    
    // Function to calculate and settle revenue
    function settleRevenue(uint256 totalRev, uint256 badDebt, uint256 feeCollection) public atState(State.Active) {
        require(totalRev > 0, "No revenue to settle.");
        
        if (feeCollection > 15) { // Fee collection rate cap at 15%
            feeCollection = 15;
        }
        
        uint256 effectiveRate = 100 - badDebt - feeCollection;
        partyARevenue = totalRev * effectiveRate * 30 / 100;
        partyBRevenue = totalRev * effectiveRate * 70 / 100;
        emit RevenueSettled(partyARevenue, partyBRevenue);
    }
    
    // Function to handle contract breach
    function breachContract(bool violationOccurred) public atState(State.Active) {
        require(violationOccurred, "No contract violation detected.");

        violationDetails = "Contract breach";
        performanceBond += 5000;
        violationCount += 1;

        if (violationCount >= 3) {
            isTerminated = true;
            terminationDate = block.timestamp;
            currentState = State.Terminated;
            payable(msg.sender).transfer(performanceBond);
        }
        currentState = State.Violated;
        emit BreachDetected(violationDetails);
    }
}
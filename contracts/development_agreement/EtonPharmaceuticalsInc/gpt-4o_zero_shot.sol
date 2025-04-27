// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract LicensingContractFSM {
    struct Party {
        string name;
        bool signed;
        address payable walletAddress;
    }

    Party public partyA;
    Party public partyB;
    uint256 public fdaDeadline = 1567382400; // "2019-09-02" in Unix timestamp
    uint256 public royaltyRate = 15; // 15%
    uint256 public executionDate;
    uint256 public netSalesRoyaltyFloor = 15000 ether;
    uint256 public calculationInterval = 120 days;
    address public licenseOwnership;
    uint256 public terminationNoticePeriod = 180 days;
    bool public supplyAgreementSigned = false;
    bool public fdaApplicationAccepted = false;
    uint256 public royalty = 0;
    uint256 public effectiveDate;
    uint256 public nextCalculationDate;
    uint256 public endDate;
    
    enum State { Draft, PendingConditions, AwaitingSupplyAgreement, AwaitingFDAAcceptance, FinalVerify, Active, Terminated, Violated }
    State public currentState;
    
    event StateTransition(State from, State to);
    event ContractSigned(string party);
    event SupplyAgreementSigned();
    event FDAApplicationAccepted();
    event RoyaltyCalculated(uint256 royaltyAmount);
    event ContractTerminated();
    event ContractBreached(string reason, uint256 damageFee, address newLicenseOwner);

    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA = Party("Aucta Pharmaceuticals, Inc.", false, _partyAWallet);
        partyB = Party("Eton Pharmaceuticals, Inc.", false, _partyBWallet);
        licenseOwnership = _partyBWallet;
        currentState = State.Draft;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA.walletAddress || msg.sender == partyB.walletAddress, "Unauthorized");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.walletAddress, "Only Party B is allowed");
        _;
    }

    function signContract() public onlyEitherParty {
        require(currentState == State.Draft, "Not in Draft state");
        
        if (msg.sender == partyA.walletAddress) {
            partyA.signed = true;
            emit ContractSigned(partyA.name);
        } else if (msg.sender == partyB.walletAddress) {
            partyB.signed = true;
            emit ContractSigned(partyB.name);
        }
        
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            transitionTo(State.PendingConditions);
        }
    }

    function transitionTo(State _nextState) internal {
        emit StateTransition(currentState, _nextState);
        currentState = _nextState;
    }

    function pendingCondition1() public {
        require(currentState == State.PendingConditions, "Not in PendingConditions state");
        transitionTo(State.AwaitingSupplyAgreement);
    }

    function pendingCondition2() public {
        require(currentState == State.PendingConditions, "Not in PendingConditions state");
        transitionTo(State.AwaitingFDAAcceptance);
    }

    function signSupplyAgreement() public onlyEitherParty {
        require(currentState == State.AwaitingSupplyAgreement, "Not in AwaitingSupplyAgreement state");
        require(block.timestamp <= executionDate + 45 days, "Signing period expired");
        supplyAgreementSigned = true;
        emit SupplyAgreementSigned();
        transitionTo(State.FinalVerify);
    }

    function acceptFDAApplication() public onlyEitherParty {
        require(currentState == State.AwaitingFDAAcceptance, "Not in AwaitingFDAAcceptance state");
        require(block.timestamp <= fdaDeadline, "FDA Deadline passed");
        fdaApplicationAccepted = true;
        emit FDAApplicationAccepted();
        transitionTo(State.FinalVerify);
    }

    function finalizeConditions() public {
        require(currentState == State.FinalVerify, "Not in FinalVerify state");
        require(supplyAgreementSigned && fdaApplicationAccepted, "Conditions not met");
        effectiveDate = block.timestamp;
        transitionTo(State.Active);
    }

    function periodicCalculateRoyalty(uint256 salesAmount) public {
        require(currentState == State.Active, "Not in Active state");
        require(salesAmount > netSalesRoyaltyFloor, "Sales amount below floor");
        require(block.timestamp < nextCalculationDate, "Calculation date over");

        royalty = (salesAmount * royaltyRate) / 100;
        nextCalculationDate = block.timestamp + calculationInterval;
        
        partyB.walletAddress.transfer(royalty);
        emit RoyaltyCalculated(royalty);
    }

    function terminateContract() public onlyPartyB {
        require(currentState == State.Active, "Not in Active state");
        require(block.timestamp > (effectiveDate + terminationNoticePeriod), "Termination notice period not met");
        transitionTo(State.Terminated);
        emit ContractTerminated();
        endDate = block.timestamp;
    }

    function onContractExpiration() public {
        require(currentState == State.Active, "Not in Active state");
        require(block.timestamp > endDate, "Not expired yet");
        licenseOwnership = partyA.walletAddress;
        transitionTo(State.Terminated);
        emit ContractTerminated();
        endDate = block.timestamp;
    }

    function breachContract(bool breachFlag, string memory breachReason, uint256 damageFee) public onlyEitherParty {
        require(currentState == State.Active, "Not in Active state");
        require(breachFlag, "Breach not flagged");
        
        licenseOwnership = partyA.walletAddress;
        emit ContractBreached(breachReason, damageFee, licenseOwnership);
        transitionTo(State.Terminated);
        endDate = block.timestamp;
    }

    function enforceExclusivity(uint256 developedProducts) public {
        require(currentState == State.Terminated, "Not in Terminated state");
        require(block.timestamp <= endDate + 2 * 365 days, "Exclusivity period ended");
        require(developedProducts > 2, "Developed products threshold not met");
        
        transitionTo(State.Violated);
    }
}
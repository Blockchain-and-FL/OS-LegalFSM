// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    // State Definitions
    enum State { Draft, Active, Terminated }
    State public currentState;

    // Party Definitions
    address public partyA;
    address public partyB;
    bool public partyASigned = false;
    bool public partyBSigned = false;

    // Contract Details
    uint256 public executionDate;
    uint256 public endDate;
    uint256 public effectivePeriod;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated = false;
    bool public buyoutStatus = false;
    uint256 public buyoutAmount = 50000;
    bool public productInspectionStatus = false;
    uint256 public nonConformityFoundDate;
    uint256 public nonConformityNoticeDate;
    string public nonConformityDetails = "";
    bool public isRenewed = false;
    bool public productReturnStatus = false;
    
    // Events
    event AgreementSigned(address indexed signer);
    event ContractRenewed(uint256 newEndDate);
    event AgreementTerminated(uint256 terminationDate, uint256 buyoutAmount);
    event NonConformityRecorded(string details, uint256 foundDate);
    event ProductReturnStatusUpdated(bool status);
    event TerminationNoticeRecorded(uint256 noticeDate);

    // Modifiers
    modifier onlyParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Not a valid party");
        _;
    }
    
    modifier inState(State _state) {
        require(currentState == _state, "Invalid state");
        _;
    }
    
    modifier afterDate(uint256 _date) {
        require(block.timestamp > _date, "Action not allowed before specified date");
        _;
    }

    modifier beforeDate(uint256 _date) {
        require(block.timestamp < _date, "Action not allowed after specified date");
        _;
    }

    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        executionDate = block.timestamp;  // Setting it on deployment for demo purposes
        effectivePeriod = 5 * 365 days;
        terminationNoticePeriod = 60 days;
        currentState = State.Draft;
    }

    function signAgreement() external onlyParty inState(State.Draft) {
        if (msg.sender == partyA) {
            partyASigned = true;
        }
        if (msg.sender == partyB) {
            partyBSigned = true;
        }
        
        emit AgreementSigned(msg.sender);
        
        if (partyASigned && partyBSigned) {
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
        }
    }

    function contractRenewalCheck() external onlyParty inState(State.Active) afterDate(endDate) {
        require(!isTerminated, "Contract is already terminated");
        isRenewed = true;
        endDate += effectivePeriod;
        emit ContractRenewed(endDate);
    }

    function terminateAgreementByBuyout(bool _buyoutStatus, uint256 _buyoutAmount) external payable onlyParty inState(State.Active) {
        require(_buyoutStatus, "Buyout status not true");
        require(msg.value >= _buyoutAmount, "Insufficient funds for buyout");
        
        (bool sent, ) = msg.sender == partyA ? partyB.call{value: _buyoutAmount}() : partyA.call{value: _buyoutAmount};
        require(sent, "Failed to transfer buyout amount");
        
        terminationDate = block.timestamp;
        buyoutAmount = _buyoutAmount;
        isTerminated = true;
        currentState = State.Terminated;
        
        emit AgreementTerminated(terminationDate, buyoutAmount);
    }

    function nonConformingProductFound(bool _productInspectionStatus) external onlyParty inState(State.Active) {
        require(_productInspectionStatus, "Product inspection status not true");
        
        nonConformityFoundDate = block.timestamp;
        nonConformityDetails = "Product doesn't meet specifications";
        
        emit NonConformityRecorded(nonConformityDetails, nonConformityFoundDate);
    }

    function nonConformingProductNoticed() external onlyParty inState(State.Active) {
        require(nonConformityFoundDate != 0 && block.timestamp <= nonConformityFoundDate + 30 days, "Notice period for non-conformance has passed");
        
        nonConformityNoticeDate = block.timestamp;
    }

    function noObjectionFromCounterparty() external onlyParty inState(State.Active) {
        require(block.timestamp > nonConformityNoticeDate + 20 days, "20 days have not passed since non-conformity notice");
        
        productReturnStatus = true;
        emit ProductReturnStatusUpdated(productReturnStatus);
    }

    function notifyTermination() external onlyParty inState(State.Active) beforeDate(endDate - terminationNoticePeriod) {
        terminationNoticeDate = block.timestamp;
        emit TerminationNoticeRecorded(terminationNoticeDate);
    }

    function terminateAgreement() external onlyParty inState(State.Active) beforeDate(endDate) {
        require(terminationNoticeDate != 0, "Termination notice must be recorded");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        
        emit AgreementTerminated(terminationDate, 0);
    }
}
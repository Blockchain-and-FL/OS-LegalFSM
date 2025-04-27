// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {

    string public constant partyAName = "VITALIBIS INC";
    string public constant partyBName = "VOTOCAST, Inc.";
    bool public partyASigned = false;
    bool public partyBSigned = false;
    uint256 public executionDate;
    uint256 public constant effectivePeriod = 1 * 365 days;
    uint256 public constant renewalPeriod = 1 * 365 days;
    uint256 public constant terminationNoticePeriod = 180 days;
    uint256 public constant nonSolicitationPeriod = 12 * 30 days;
    bool public nonSolicitationViolated = false;
    uint256 public adjustRateNoticeDate;
    uint256 public adjustFeeDate;
    uint256 public constant expectedRateChangeLimit = 10;
    uint256 public constant rateChangeNoticePeriod = 30 days;
    bool public rateChangeApproval = false;
    bool public ownershipTransfer = true;
    string public constant agreementJurisdiction = "California";
    uint256 public terminationDate;
    bool public isTerminated = false;
    bool public isRenewed = false;
    
    enum State { Draft, Active, Terminated }
    State public currentState = State.Draft;

    event AgreementSigned(address indexed signedBy);
    event ContractRenewed(uint256 newEndDate);
    event TerminationNotified();
    event ContractTerminated(uint256 terminationDate);
    event RateNoticeAdjusted(uint256 adjustRateNoticeDate);
    event FeeAdjusted(uint256 adjustFeeDate);
    event ServiceInterruptionEnforced(uint256 penaltyTransferred);
    event NonSolicitationEnforced(uint256 penaltyTransferred);
    event OwnershipTransferred(string newOwnership);

    modifier onlyDuring(State state) {
        require(currentState == state, "Invalid state operation");
        _;
    }

    modifier onlyBefore(uint256 time) {
        require(block.timestamp < time, "Action cannot be performed after the specified time");
        _;
    }

    modifier onlyAfter(uint256 time) {
        require(block.timestamp > time, "Action cannot be performed before the specified time");
        _;
    }

    function signAgreement() public onlyDuring(State.Draft) {
        if (msg.sender == partyAName) {
            partyASigned = true;
        } else if (msg.sender == partyBName) {
            partyBSigned = true;
        }

        emit AgreementSigned(msg.sender);

        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            currentState = State.Active;
        }
    }

    function contractRenewalCheck(uint256 endDate) public onlyDuring(State.Active) onlyAfter(endDate) {
        require(!isTerminated, "Contract is terminated");
        isRenewed = true;
        uint256 newEndDate = endDate + renewalPeriod;
        emit ContractRenewed(newEndDate);
    }

    function notifyTermination(uint256 endDate) public onlyDuring(State.Active) onlyBefore(endDate - terminationNoticePeriod) {
        emit TerminationNotified();
    }

    function terminateAgreement() public onlyDuring(State.Active) onlyBefore(executionDate + effectivePeriod) {
        require(terminationNoticeDate != 0, "Termination notice must exist");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit ContractTerminated(terminationDate);
    }

    function adjustRateNotice(uint256 rateChangeLimit, bool rateChangeDocumentation) public onlyDuring(State.Active) {
        require(isRenewed, "Contract must be renewed first");
        if (rateChangeLimit < expectedRateChangeLimit || (rateChangeLimit > expectedRateChangeLimit && rateChangeDocumentation)) {
            rateChangeApproval = true;
            adjustRateNoticeDate = block.timestamp;
            emit RateNoticeAdjusted(adjustRateNoticeDate);
        }
    }

    function adjustFee() public onlyDuring(State.Active) onlyAfter(adjustRateNoticeDate + rateChangeNoticePeriod) {
        adjustFeeDate = block.timestamp;
        emit FeeAdjusted(adjustFeeDate);
    }

    function checkServiceInterruption(uint256 serviceInterruptHour, uint256 currentMonthFee, uint256 penaltyFee) public onlyDuring(State.Active) {
        if (serviceInterruptHour > 1 hours && penaltyFee < currentMonthFee) {
            payable(partyAName).transfer(penaltyFee);
            emit ServiceInterruptionEnforced(penaltyFee);
        }
    }

    function enforceNonSolicitation(uint256 salary, bool _nonSolicitationViolated, uint256 endDate) public onlyDuring(State.Active) {
        if ((_nonSolicitationViolated && block.timestamp < endDate + nonSolicitationPeriod) || 
            (_nonSolicitationViolated && block.timestamp < terminationDate + nonSolicitationPeriod)) {
            uint256 penalty = 2 * salary;
            payable(msg.sender).transfer(penalty);
            emit NonSolicitationEnforced(penalty);
        }
    }

    function transferOwnership() public onlyDuring(State.Active) {
        require(ownershipTransfer, "Ownership transfer not allowed");
        emit OwnershipTransferred(partyBName);
    }
    
    receive() external payable {}
} 

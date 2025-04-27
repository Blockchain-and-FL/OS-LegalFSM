// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { Draft, Active, Terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA = Party("VITALIBIS INC", payable(0xAbC123...), false);
    Party public partyB = Party("VOTOCAST, Inc.", payable(0xDeF456...), false);

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public adjustRateNoticeDate;
    uint256 public adjustFeeDate;

    uint256 constant effectivePeriod = 365 days;
    uint256 constant renewalPeriod = 365 days;
    uint256 constant terminationNoticePeriod = 180 days;
    uint256 constant nonSolicitationPeriod = 12 * 30 days;
    uint256 constant rateChangeNoticePeriod = 30 days;
    uint256 constant expectedRateChangeLimit = 10;
    
    bool public isTerminated = false;
    bool public isRenewed = false;
    
    bool public rateChangeApproval = false;
    bool public rateChangeDocumentation = false;
    bool public ownershipTransfer = true;
    bool public nonSolicitationViolated = false;
    
    string public agreementJurisdiction = "California";
    string public patentOwnership = partyB.name;

    event StateTransition(State previousState, State newState);
    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event adjust_rate_notice();
    event adjust_fee();
    event check_service_interruption();
    event enforce_non_solicitation();
    event transfer_ownership();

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
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit sign_agreement();
    }

    function contractRenewalCheck() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met.");
        
        isRenewed = true;
        endDate += renewalPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Too late for termination notice.");
        
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Termination conditions not met.");
        
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit terminate_agreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function adjustRateNotice(uint256 rateChangeLimit, bool documentation) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(isRenewed, "Not renewed.");
        
        if (rateChangeLimit < expectedRateChangeLimit) {
            rateChangeApproval = true;
        } else if (rateChangeLimit > expectedRateChangeLimit) {
            if (documentation) {
                rateChangeApproval = true;
            }
        }
        
        if (rateChangeApproval) {
            adjustRateNoticeDate = block.timestamp;
        }
        
        emit adjust_rate_notice();
    }

    function adjustFee() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > adjustRateNoticeDate + rateChangeNoticePeriod, "Fee adjustment conditions not met.");
        
        adjustFeeDate = block.timestamp;
        emit adjust_fee();
    }

    function checkServiceInterruption(uint256 serviceInterruptHour, uint256 currentMonthFee, uint256 penaltyFee) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(serviceInterruptHour > 1 hours && penaltyFee < currentMonthFee, "Conditions not met.");

        safeTransfer(partyA.wallet, penaltyFee);
        emit check_service_interruption();
    }

    function enforceNonSolicitation(uint256 salary, bool violation) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= (nonSolicitationPeriod + endDate) || block.timestamp <= (nonSolicitationPeriod + terminationDate), "Non-solicitation period ended.");
        require(violation, "No violation.");

        uint256 penalty = 2 * salary;
        address payable target = msg.sender == partyA.wallet ? partyB.wallet : partyA.wallet;
        
        safeTransfer(target, penalty);
        emit enforce_non_solicitation();
    }

    function transferOwnership() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(ownershipTransfer, "Ownership transfer not allowed.");
        
        patentOwnership = partyB.name;
        emit transfer_ownership();
    }

    function safeTransfer(address payable recipient, uint256 amount) internal {
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }
}
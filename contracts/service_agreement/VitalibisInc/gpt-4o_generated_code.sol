// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    address public partyA;
    address public partyB;
    bool public partyASigned;
    bool public partyBSigned;
    uint256 public executionDate;
    uint256 public endDate;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public adjustRateNoticeDate;
    uint256 public adjustFeeDate;
    bool public isRenewed;
    bool public isTerminated;
    bool public rateChangeApproval;

    enum State { Draft, Active, Terminated }
    State public currentState;

    event SignAgreement();
    event StateTransition(State from, State to);
    event ContractRenewalCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event AdjustRateNotice();
    event AdjustFee();
    event CheckServiceInterruption(uint256 penaltyFee);
    event EnforceNonSolicitation(uint256 penalty);
    event TransferOwnership();

    modifier inState(State state) {
        require(currentState == state, "Invalid state.");
        _;
    }

    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        currentState = State.Draft;
    }

    function signAgreement() public inState(State.Draft) {
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        
        if (msg.sender == partyA) {
            partyASigned = true;
        }else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            endDate = executionDate + 365 days; // Effective period is 1 year
            currentState = State.Active;
            emit SignAgreement();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck() public inState(State.Active) {
        require(block.timestamp > endDate && !isTerminated, "Cannot renew.");
        
        isRenewed = true;
        endDate += 365 days; // Renewal period is 1 year
        emit ContractRenewalCheck();
    }

    function notifyTermination() public inState(State.Active) {
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= endDate - 180 days, "Termination notice period passed.");
        
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public inState(State.Active) {
        require(block.timestamp <= endDate, "Agreement already ended.");
        require(terminationNoticeDate != 0, "No termination notice.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function adjustRateNotice(uint256 rateChangeLimit, bool rateChangeDocumentation) public inState(State.Active) {
        require(msg.sender == partyB, "Only partyB can adjust rate.");
        require(isRenewed, "Contract not renewed.");
        
        if (rateChangeLimit < 10) {
            rateChangeApproval = true;
        } else if (rateChangeLimit > 10 && rateChangeDocumentation) {
            rateChangeApproval = true;
        }
        
        if (rateChangeApproval) {
            adjustRateNoticeDate = block.timestamp;
            emit AdjustRateNotice();
        }
    }

    function adjustFee() public inState(State.Active) {
        require(msg.sender == partyB, "Only partyB can adjust fee.");
        require(block.timestamp >= adjustRateNoticeDate + 30 days, "Cannot adjust fee yet.");

        adjustFeeDate = block.timestamp;
        emit AdjustFee();
    }

    function checkServiceInterruption(uint256 serviceInterruptHour, uint256 currentMonthFee, uint256 penaltyFee) public inState(State.Active) {
        require(msg.sender == partyB, "Only partyB can check service interruption.");
        require(serviceInterruptHour > 1 * 1 hours, "Insufficient interruption duration.");
        require(penaltyFee < currentMonthFee, "Penalty exceeds current month fee.");

        safeTransfer(payable(partyA), penaltyFee);
        emit CheckServiceInterruption(penaltyFee);
    }

    function enforceNonSolicitation(uint256 salary, bool nonSolicitationViolated) public inState(State.Active) {
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require((block.timestamp <= endDate + 12 * 30 days) || 
                (block.timestamp <= terminationDate + 12 * 30 days), "Non-solicitation period passed.");
        require(nonSolicitationViolated, "No non-solicitation violation.");

        uint256 penalty = salary * 2;
        safeTransfer(payable(msg.sender == partyA ? partyB : partyA), penalty);
        emit EnforceNonSolicitation(penalty);
    }

    function transferOwnership() public inState(State.Active) {
        require(msg.sender == partyA, "Only partyA can transfer ownership.");
        require(ownershipTransfer, "Ownership transfer condition not met.");
        
        emit TransferOwnership();
    }

    function safeTransfer(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Insufficient balance.");
        (bool success,) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }
}
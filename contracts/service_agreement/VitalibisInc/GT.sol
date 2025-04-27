// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

enum State { draft, active, terminated }

contract Agreement {

    address payable public partyA;
    address payable public partyB;
    string public partyAName;
    string public partyBName;
    uint256 public executionDate;
    uint256 public endDate;
    uint256 public effectivePeriod = 365 days; // 1 year
    uint256 public renewalPeriod = 365 days; // 1 year
    uint256 public terminationNoticePeriod = 180 days;
    uint256 public nonSolicitationPeriod = 365 days; // 12 months
    bool public nonSolicitationViolated;
    uint256 public expectedRateChangeLimit = 1000; // Representing 10% (using basis points to avoid floating-point)
    uint256 public rateChangeNoticePeriod = 30 days;
    bool public rateChangeApproval;
    bool public rateChangeDocumentation;
    bool public ownershipTransfer = true;
    string public patentOwnership;
    string public agreementJurisdiction = "California";
    uint256 public terminationDate;
    bool public isTerminated;
    bool public isRenewed;

    bool public partyASigned;
    bool public partyBSigned;
    uint256 public terminationNoticeDate;
    uint256 public adjustRateNoticeDate;
    uint256 public adjustFeeDate;
    State public currentState;

    bool private locked;  // reentrancy lock


    constructor(address payable _partyA, address payable _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        partyAName = "VITALIBIS INC";
        partyBName = "VOTOCAST, Inc.";
        patentOwnership = partyBName;
        currentState = State.draft;
    }

    modifier nonReentrant() {
        require(!locked, "ReentrancyGuard: reentrant call");
        locked = true;
        _;
        locked = false;
    }


    modifier inState(State _state) {
        require(currentState == _state, "Invalid state");
        _;
    }

    modifier onlyPartyA() {
        require(msg.sender == partyA, "Not Party A");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Not Party B");
        _;
    }

    modifier eitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Not authorized party");
        _;
    }


    function safeTransfer(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Insufficient balance.");
        (bool success,) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }

    event signed_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event adjust_rate_notice();
    event adjust_fee();
    event check_service_interruption();
    event enforce_non_solicitation();
    event transfer_ownership();
    event StateTransition(State from, State to);



    function signAgreement() external eitherParty inState(State.draft) nonReentrant {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }

        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit signed_agreement();
    }


    function contractRenewalCheck() external inState(State.active) nonReentrant {
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met");
        isRenewed = true;
        endDate = endDate + renewalPeriod;
        emit contract_renewal_check();
    }


    function notifyTermination() external eitherParty inState(State.active) nonReentrant {
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late for termination notice");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() external inState(State.active) nonReentrant {
        require(block.timestamp < endDate && terminationNoticeDate != 0 , "Termination conditions not met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }


    function adjustRateNotice(uint256 rateChangeLimit, bool _rateChangeDocumentation) external onlyPartyB inState(State.active) nonReentrant {
        require(isRenewed, "Contract not renewed");

        if (rateChangeLimit < expectedRateChangeLimit) {
            rateChangeApproval = true;
        } else if (_rateChangeDocumentation) {
            rateChangeApproval = true;
            rateChangeDocumentation = true; // Store documentation status
        }

        if (rateChangeApproval) {
            adjustRateNoticeDate = block.timestamp;
        }
        emit adjust_rate_notice();
    }


    function adjustFee() external onlyPartyB inState(State.active) nonReentrant {
        require(block.timestamp > adjustRateNoticeDate + rateChangeNoticePeriod, "Rate change notice period not over");
        adjustFeeDate = block.timestamp;
        emit adjust_fee();
    }



    function checkServiceInterruption(uint256 serviceInterruptHour, uint256 currentMonthFee, uint256 penaltyFee) external onlyPartyB inState(State.active) nonReentrant{
        require(serviceInterruptHour > 1 hours && penaltyFee < currentMonthFee, "Service Interruption conditions not met.");
        safeTransfer(partyA, penaltyFee);
        emit check_service_interruption();
    }


    function enforceNonSolicitation(uint256 salary, bool _nonSolicitationViolated) external eitherParty inState(State.active) nonReentrant{
        require((block.timestamp < endDate + nonSolicitationPeriod || block.timestamp < terminationDate + nonSolicitationPeriod) && _nonSolicitationViolated, "Non-solicitation conditions not met.");
        uint256 penalty = salary * 2;
        nonSolicitationViolated = true;  // Update state variable

        safeTransfer(payable(msg.sender == partyA ? partyB : partyA), penalty);

        emit enforce_non_solicitation();

    }



    function transferOwnership() external onlyPartyA inState(State.active) nonReentrant {
        require(ownershipTransfer, "Ownership transfer not allowed.");
        patentOwnership = partyBName;
        emit transfer_ownership();
    }

}


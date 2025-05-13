// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { drafted, active, terminated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint public executionDate;
    uint public effectivePeriod;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isRenewed;
    bool public isTerminated;

    uint public minimumRoyaltyFee;
    uint[] public royaltyPaymentHistory;
    string public violationDetails;
    uint public violationDate;
    uint public guaranteedSalesTarget;
    uint public actualSales;
    uint public developmentCost;
    uint public insuranceCoverageRequired;
    string public insuranceProof;
    uint public endDate;
    bool public IPLicenseOffered;
    uint public IPDate;

    event StateTransition(State previousState, State newState);
    event SignAgreement();
    event ContractRenewalCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event BreachSalesTarget();
    event PayRoyaltyFee();
    event OfferIPLicense();
    event UseIntellectualProperty();
    event ProvideInsuranceProof();

    modifier onlyEitherParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor(address _partyA, address _partyB) {
        partyA = Party("T&B", _partyA, false);
        partyB = Party("LEA", _partyB, false);
        executionDate = 1671772800;
        effectivePeriod = 5 * 365 days;
        renewPeriod = 5 * 365 days;
        terminationNoticePeriod = 90 days;
        minimumRoyaltyFee = 200000 * 1e18;
        guaranteedSalesTarget = 1000000;
        insuranceCoverageRequired = 10000000 * 1e18;
        currentState = State.drafted;
    }

    function signAgreement() public {
        require(currentState == State.drafted, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit SignAgreement();
            emit StateTransition(State.drafted, State.active);
        }
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state.");
        require(block.timestamp > endDate, "Contract period not ended.");
        require(!isTerminated, "Contract is terminated.");

        isRenewed = true;
        endDate += renewPeriod;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice period passed.");

        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state.");
        require(block.timestamp <= endDate, "Contract period ended.");
        require(terminationNoticeDate != 0, "No termination notice given.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit TerminateAgreement();
        emit StateTransition(State.active, State.terminated);
    }

    function breachSalesTarget(uint actualSalesInput) public {
        require(currentState == State.active, "Invalid state.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp > executionDate + 365 days, "Time period condition not met.");
        require(actualSalesInput < guaranteedSalesTarget, "Sales target not breached.");

        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit BreachSalesTarget();
        emit StateTransition(State.active, State.terminated);
    }

    function payRoyaltyFee(uint monthlyFee, uint monthlyRoyaltyFee, uint salesRoyaltyFee) public {
        require(currentState == State.active, "Invalid state.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > executionDate + 6 * 30 days, "Time condition not met.");

        if (monthlyFee > monthlyRoyaltyFee && monthlyFee > salesRoyaltyFee && monthlyFee > minimumRoyaltyFee) {
            transferTo(payable(partyA.wallet), monthlyFee);
        }
        royaltyPaymentHistory.push(monthlyFee);
        emit PayRoyaltyFee();
    }

    function notifyTerminationForLowPayments() public {
        require(currentState == State.active, "Invalid state.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");

        uint count = 0;
        for (uint i = royaltyPaymentHistory.length; i > 0 && count < 6; i--) {
            if (royaltyPaymentHistory[i - 1] < minimumRoyaltyFee) count++;
            else break;
        }
        require(count >= 6, "Royalty payment condition not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit NotifyTermination();
        emit StateTransition(State.active, State.terminated);
    }

    function offerIPLicense(string memory IPDetails, uint devCost) public {
        require(currentState == State.active, "Invalid state.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= executionDate + effectivePeriod, "Effective period ended.");

        IPLicenseOffered = true;
        IPDate = block.timestamp;
        developmentCost = devCost;
        emit OfferIPLicense();
    }

    function useIntellectualProperty() public {
        require(currentState == State.active, "Invalid state.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(IPLicenseOffered, "IP License not offered.");
        require(block.timestamp <= IPDate + 90 days, "Use period expired.");

        transferTo(payable(partyB.wallet), developmentCost);
        emit UseIntellectualProperty();
    }

    function provideInsuranceProof(string memory insuranceProofInput, uint insuranceCoverage) public {
        require(currentState == State.active, "Invalid state.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(insuranceCoverage >= insuranceCoverageRequired, "Insurance coverage not met.");

        insuranceProof = insuranceProofInput;
        emit ProvideInsuranceProof();
    }

    function transferTo(address payable recipient, uint amount) internal {
        require(address(this).balance >= amount, "Insufficient balance.");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }

    receive() external payable {}
}
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { draft, active, terminated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA = Party("T&B", 0xAbC123..., false);
    Party public partyB = Party("LEA", 0xDef456..., false);

    uint256 public executionDate = 1703280000; // 2023-12-23
    uint256 public effectivePeriod = 5 * 365 days;
    bool public isRenewed = false;
    uint256 public renewPeriod = 5 * 365 days;
    uint256 public terminationNoticePeriod = 90 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public endDate;
    uint256 public minimumRoyaltyFee = 200000 * 1e18; // Assume USD to Wei conversion
    uint256[] public royaltyPaymentHistory;
    string public violationDetails;
    uint256 public violationDate;
    bool public isTerminated = false;
    uint256 public guaranteedSalesTarget = 1000000;
    uint256 public insuranceCoverageRequired = 10000000 * 1e18; // Assume USD to Wei conversion
    uint256 public actualSales;
    uint256 public developmentCost;
    bool public IPLicenseOffered;
    uint256 public IPDate;
    string public insuranceProof;

    event StateTransition(State from, State to);
    event SignAgreement();
    event ContractRenewalCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event BreachSalesTarget();
    event PayRoyaltyFee();
    event OfferIPLicense();
    event UseIntellectualProperty();
    event ProvideInsuranceProof();

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor() {
        currentState = State.draft;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.draft, "Invalid state transition.");
        
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        
        emit SignAgreement();

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met.");
        
        isRenewed = true;
        endDate += renewPeriod;
        
        emit ContractRenewalCheck();
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice period passed.");
        
        terminationNoticeDate = block.timestamp;
        
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Termination conditions not met.");
        
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        
        emit TerminateAgreement();
        emit StateTransition(State.active, State.terminated);
    }

    function breachSalesTarget(uint256 _actualSales) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp > executionDate + 365 days && _actualSales < guaranteedSalesTarget, "Breach conditions not met.");
        
        actualSales = _actualSales;
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        
        emit BreachSalesTarget();
        emit StateTransition(State.active, State.terminated);
    }

    function payRoyaltyFee(uint256 monthlyFee, uint256 monthlyRoyaltyFee, uint256 salesRoyaltyFee) public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > executionDate + 180 days, "Payment conditions not met.");
        
        if (monthlyFee > monthlyRoyaltyFee && monthlyFee > salesRoyaltyFee && monthlyFee > minimumRoyaltyFee) {
            transferTo(payable(partyA.wallet), monthlyFee);
        }
        
        royaltyPaymentHistory.push(monthlyFee);
        
        emit PayRoyaltyFee();
    }

    function notifyTerminationDueToRoyalty() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        
        uint256 count = 0;
        for (uint256 i = royaltyPaymentHistory.length; i > 0 && count < 6; i--) {
            if (royaltyPaymentHistory[i - 1] < minimumRoyaltyFee) {
                count++;
            } else {
                break;
            }
        }
        
        require(count == 6, "Royalty payment conditions not met.");
        
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        
        emit NotifyTermination();
        emit StateTransition(State.active, State.terminated);
    }

    function offerIPLicense(string memory IPDetails, uint256 _developmentCost) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= endDate, "Effective period passed.");
        
        IPLicenseOffered = true;
        IPDate = block.timestamp;
        developmentCost = _developmentCost;
        
        emit OfferIPLicense();
    }

    function useIntellectualProperty() public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(IPLicenseOffered && block.timestamp <= IPDate + 90 days, "IP usage conditions not met.");
        
        transferTo(payable(partyB.wallet), developmentCost);
        
        emit UseIntellectualProperty();
    }

    function provideInsuranceProof(string memory _insuranceProof, uint256 insuranceCoverage) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(insuranceCoverage >= insuranceCoverageRequired, "Insurance coverage insufficient.");
        
        insuranceProof = _insuranceProof;
        
        emit ProvideInsuranceProof();
    }

    function transferTo(address payable recipient, uint256 amount) internal {
        require(address(this).balance >= amount, "Insufficient balance.");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }

    receive() external payable {}
}
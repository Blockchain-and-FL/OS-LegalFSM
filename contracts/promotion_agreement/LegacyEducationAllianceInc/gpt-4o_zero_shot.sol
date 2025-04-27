// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    struct Party {
        string name;
        bool signed;
    }
    
    Party public partyA;
    Party public partyB;
    
    uint256 public executionDate;
    uint256 public effectivePeriod;
    bool public isRenewed;
    uint256 public renewPeriod;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public minimumRoyaltyFee;
    uint256[] public royaltyPaymentHistory;
    string public violationDetails;
    uint256 public violationDate;
    bool public isTerminated;
    uint256 public guaranteedSalesTarget;
    uint256 public insuranceCoverageRequired;
    uint256 public actualSales;
    uint256 public developmentCost;
    uint256 public endDate;
    bool public IPLicenseOffered;
    uint256 public IPDate;
    string public insuranceProof;

    enum State { Draft, Active, Terminated }
    State public currentState;

    event AgreementSigned(string byParty);
    event ContractRenewed();
    event TerminationNotified(string byParty);
    event AgreementTerminated();
    event BreachOfSalesTarget();
    event RoyaltyFeePaid(uint256 amount);
    event IPLicenseOffered();
    event IntellectualPropertyUsed(uint256 developmentCost);
    event InsuranceProofProvided(string proof);

    constructor() {
        partyA = Party("T&B", false);
        partyB = Party("LEA", false);
        executionDate = 1703376000; // 2023-12-23 in Unix timestamp
        effectivePeriod = 5 * 365 days;
        isRenewed = false;
        renewPeriod = 5 * 365 days;
        terminationNoticePeriod = 90 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        minimumRoyaltyFee = 200_000; // in USD
        isTerminated = false;
        guaranteedSalesTarget = 1_000_000;
        insuranceCoverageRequired = 10_000_000;
        actualSales = 0;
        developmentCost = 0;
        currentState = State.Draft;
    }

    modifier onlyStates(State _state) {
        require(currentState == _state, "Invalid state.");
        _;
    }

    modifier onlyParty(string memory _party) {
        require(keccak256(abi.encodePacked(_party)) == keccak256(abi.encodePacked(partyA.name)) || 
                keccak256(abi.encodePacked(_party)) == keccak256(abi.encodePacked(partyB.name)), 
                "Unauthorized Party");
        _;
    }

    function signAgreement(string calldata _partyName) external onlyStates(State.Draft) onlyParty(_partyName) {
        if (keccak256(abi.encodePacked(_partyName)) == keccak256(abi.encodePacked(partyA.name))) {
            partyA.signed = true;
            emit AgreementSigned(partyA.name);
        } else if (keccak256(abi.encodePacked(_partyName)) == keccak256(abi.encodePacked(partyB.name))) {
            partyB.signed = true;
            emit AgreementSigned(partyB.name);
        }
        
        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
        }
    }

    function contractRenewalCheck() external onlyStates(State.Active) {
        require(block.timestamp > endDate && !isTerminated, "Cannot renew contract.");
        isRenewed = true;
        endDate += renewPeriod;
        emit ContractRenewed();
    }

    function notifyTermination(string calldata _partyName) external onlyStates(State.Active) onlyParty(_partyName) {
        require(block.timestamp <= endDate - terminationNoticePeriod, "Notice period elapsed.");
        terminationNoticeDate = block.timestamp;
        emit TerminationNotified(_partyName);
    }

    function terminateAgreement() external onlyStates(State.Active) {
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Cannot terminate agreement.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit AgreementTerminated();
    }

    function breachSalesTarget(uint256 _actualSales) external onlyStates(State.Active) onlyParty(partyA.name) {
        require(block.timestamp > executionDate + 365 days && _actualSales < guaranteedSalesTarget, "Sales target not breached.");
        actualSales = _actualSales;
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
        emit BreachOfSalesTarget();
    }

    function payRoyaltyFee(uint256 _monthlyFee, uint256 _monthlyRoyaltyFee, uint256 _salesRoyaltyFee) external onlyStates(State.Active) onlyParty(partyB.name) {
        require(block.timestamp > executionDate + 180 days, "Royalty fee not due.");
        
        uint256 maxFee = _monthlyRoyaltyFee;
        if (_salesRoyaltyFee > maxFee) {
            maxFee = _salesRoyaltyFee;
        }
        if (minimumRoyaltyFee > maxFee) {
            maxFee = minimumRoyaltyFee;
        }
        
        require(_monthlyFee > maxFee, "Monthly fee is too low.");
        
        (bool sent, ) = payable(address(this)).call{value: _monthlyFee * 1 ether}("");
        require(sent, "Failed to send Ether");
        
        royaltyPaymentHistory.push(_monthlyFee);
        emit RoyaltyFeePaid(_monthlyFee);
    }

    function checkRoyaltyHistoryAndTerminate() external onlyStates(State.Active) onlyParty(partyA.name) {
        require(royaltyPaymentHistory.length >= 6, "Insufficient payment history.");
        
        for (uint256 i = royaltyPaymentHistory.length - 6; i < royaltyPaymentHistory.length; i++) {
            require(royaltyPaymentHistory[i] < minimumRoyaltyFee, "Sufficient payment detected.");
        }
        
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit AgreementTerminated();
    }

    function offerIPLicense(string calldata _IPDetails, uint256 _developmentCost) external onlyStates(State.Active) onlyParty(partyB.name) {
        require(block.timestamp >= executionDate && block.timestamp <= endDate, "Outside effective period.");
        
        IPLicenseOffered = true;
        IPDate = block.timestamp;
        developmentCost = _developmentCost;
        
        emit IPLicenseOffered();
    }

    function useIntellectualProperty() external onlyStates(State.Active) onlyParty(partyA.name) {
        require(IPLicenseOffered && block.timestamp <= IPDate + 90 days, "IP license not available.");
        
        (bool sent, ) = payable(address(this)).call{value: developmentCost * 1 ether}("");
        require(sent, "Failed to send Ether");
        
        emit IntellectualPropertyUsed(developmentCost);
    }

    function provideInsuranceProof(string calldata _insuranceProof, uint256 _insuranceCoverage) external onlyStates(State.Active) onlyParty(partyB.name) {
        require(_insuranceCoverage >= insuranceCoverageRequired, "Insufficient insurance coverage.");
        
        insuranceProof = _insuranceProof;
        emit InsuranceProofProvided(insuranceProof);
    }

    receive() external payable {
        // Function to receive Ether
    }
}
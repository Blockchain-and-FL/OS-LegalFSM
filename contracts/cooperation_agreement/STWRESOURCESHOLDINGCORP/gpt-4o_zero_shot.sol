// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    // Parties involved in the contract
    struct Party {
        string name;
        bool signed;
    }
    
    Party public partyA = Party("City of Fort Stockton", false);
    Party public partyB = Party("STW Resources Holding Corp", false);

    // Contract parameters
    uint256 public executionDate;
    uint256 public effectivePeriod = 30 * 365 days;
    uint256 public endDate;
    bool public isRenewed = false;
    uint256 public renewPeriod = 365 days;
    uint256 public terminationNoticePeriod = 60 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated = false;
    uint256 public royaltyCOFS = 17;
    uint256 public royaltyOther = 7;
    bool public CRAProductionOption = false;
    uint256 public CRAProductionOptionDeadline;
    uint256 public monthlyRoyaltyPayment = 500;
    uint256 public monthlyRoyaltyPeriodLimit = 3 * 365 days;
    uint256 public postWellStudyCompletionDate;
    uint256 public minProductionRate = 1200; // Gallons per minute
    uint256 public wellConstructionDeadline;
    bool public isReimbursed = false;
    bool public criticalCriterionMet = false;
    bool public waterConveyanceTransferred = false;
    bool public insuranceProvided = false;

    // Events
    event ContractSigned();
    event ContractRenewed();
    event TerminationNoticeGiven();
    event ContractTerminated();
    event CRAProductionOptionExercised();
    event RoyaltyCalculatedAndTransferred(uint256 amount);
    event ProductionRateValidated();
    event InsuranceProvided();
    event UnilateralTerminationByCOFS();

    // Modifiers
    modifier onlyParty(string memory actor) {
        require(
            keccak256(bytes(actor)) == keccak256(bytes(partyA.name)) || 
            keccak256(bytes(actor)) == keccak256(bytes(partyB.name)),
            "Must be a valid party"
        );
        _;
    }

    modifier onlyActive() {
        require(block.timestamp >= executionDate && !isTerminated, "Contract is not active");
        _;
    }

    // Functions for FSM
    function signAgreement(string memory actor) public onlyParty(actor) {
        if (keccak256(bytes(actor)) == keccak256(bytes(partyA.name))) {
            partyA.signed = true;
        } else if (keccak256(bytes(actor)) == keccak256(bytes(partyB.name))) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            emit ContractSigned();
        }
    }

    function contractRenewalCheck() public onlyActive {
        require(block.timestamp > endDate && !isTerminated, "Cannot renew yet");
        isRenewed = true;
        endDate += renewPeriod;
        emit ContractRenewed();
    }

    function notifyTermination(string memory actor) public onlyParty(actor) onlyActive {
        require(block.timestamp >= endDate - terminationNoticePeriod, "Termination notice period not reached");
        terminationNoticeDate = block.timestamp;
        emit TerminationNoticeGiven();
    }

    function terminateAgreement() public onlyActive {
        require(
            block.timestamp < endDate && terminationNoticeDate != 0,
            "Cannot terminate without notice within the allowed period"
        );
        terminationDate = block.timestamp;
        isTerminated = true;
        emit ContractTerminated();
    }

    function exerciseCRAProductionOption(string memory actor) public onlyParty(actor) onlyActive {
        require(keccak256(bytes(actor)) == keccak256(bytes(partyB.name)), "Only partyB can exercise this option");
        require(block.timestamp < CRAProductionOptionDeadline, "Deadline passed");
        CRAProductionOption = true;
        wellConstructionDeadline = block.timestamp + 365 days;
        emit CRAProductionOptionExercised();
    }

    function calculateRoyaltyLocal(uint256 localSalesRevenue, string memory actor) public onlyParty(actor) onlyActive {
        require(keccak256(bytes(actor)) == keccak256(bytes(partyB.name)), "Only partyB can calculate local royalty");
        require(!CRAProductionOption, "CRA Production Option is exercised");

        uint256 royaltyAmount = (localSalesRevenue * royaltyCOFS) / 1000;
        payable(address(uint160(bytes20(keccak256(abi.encodePacked(partyA.name)))))).transfer(royaltyAmount);
        emit RoyaltyCalculatedAndTransferred(royaltyAmount);
    }

    function calculateRoyaltyOther(uint256 otherSalesRevenue, string memory actor) public onlyParty(actor) onlyActive {
        require(keccak256(bytes(actor)) == keccak256(bytes(partyB.name)), "Only partyB can calculate other royalty");
        require(!CRAProductionOption, "CRA Production Option is exercised");

        uint256 royaltyAmount = (otherSalesRevenue * royaltyOther) / 1000;
        payable(address(uint160(bytes20(keccak256(abi.encodePacked(partyA.name)))))).transfer(royaltyAmount);
        emit RoyaltyCalculatedAndTransferred(royaltyAmount);
    }

    function validateProductionRate(uint256 actualProductionRate, string memory actor) public onlyParty(actor) onlyActive {
        require(keccak256(bytes(actor)) == keccak256(bytes(partyB.name)), "Only partyB can validate production rate");
        require(actualProductionRate >= minProductionRate, "Production rate is below the minimum threshold");

        criticalCriterionMet = true;
        emit ProductionRateValidated();
    }

    function provideInsurance(string memory actor) public onlyParty(actor) onlyActive {
        require(keccak256(bytes(actor)) == keccak256(bytes(partyB.name)), "Only partyB can provide insurance");
        require(block.timestamp > executionDate, "Contract execution date not passed");

        insuranceProvided = true;
        emit InsuranceProvided();
    }

    function unilateralTerminationByCOFS(uint256 reimbursePartyBCost, string memory actor) public onlyParty(actor) {
        require(keccak256(bytes(actor)) == keccak256(bytes(partyA.name)), "Only partyA can terminate unilaterally");
        
        payable(address(uint160(bytes20(keccak256(abi.encodePacked(partyB.name)))))).transfer(reimbursePartyBCost);
        isTerminated = true;
        emit UnilateralTerminationByCOFS();
    }
}
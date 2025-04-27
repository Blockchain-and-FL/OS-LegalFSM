pragma solidity ^0.8.0;

contract WaterRightsAgreement {

    enum State { draft, active, terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public effectivePeriod;
    bool public isRenewed;
    uint256 public renewPeriod;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    uint256 public royaltyCOFS;
    uint256 public royaltyOther;
    bool public CRAProductionOption;
    uint256 public CRAProductionOptionDeadline;
    uint256 public monthlyRoyaltyPayment;
    uint256 public monthlyRoyaltyPeriodLimit;
    uint256 public postWellStudyCompletionDate;
    uint256 public minProductionRate;
    uint256 public wellConstructionDeadline;
    bool public isReimbursed;
    bool public criticalCriterionMet;
    bool public waterConveyanceTransferred;
    bool public insuranceProvided;


    event StateTransition(State from, State to);
    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event exercise_cra_production_option();
    event calculate_royalty_local();
    event calculate_royalty_other();
    event validate_production_rate();
    event provide_insurance();
    event unilateral_termination_by_cofs();
    event make_payment();


    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA.name = "City of Fort Stockton";
        partyB.name = "STW Resources Holding Corp";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        effectivePeriod = 30 * 365 days;
        renewPeriod = 1 * 365 days;
        terminationNoticePeriod = 60 days;
        royaltyCOFS = 170;
        royaltyOther = 70;
        monthlyRoyaltyPayment = 500;
        monthlyRoyaltyPeriodLimit = 3 * 365 days;
        minProductionRate = 1200;
        currentState = State.draft;
    }


    function safeTransfer(address payable _to, uint256 _amount) internal {
        require(address(this).balance >= _amount, "Insufficient balance for transfer.");
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet){
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met.");

        isRenewed = true;
        endDate = endDate + renewPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp + terminationNoticePeriod >= endDate, "Too early for termination notice.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Termination conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function exerciseCRAProductionOption() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < CRAProductionOptionDeadline, "Deadline passed.");

        CRAProductionOption = true;
        wellConstructionDeadline = block.timestamp + 365 days;
        emit exercise_cra_production_option();
    }

    function calculateRoyaltyLocal(uint256 localSalesRevenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(!CRAProductionOption, "CRA Production Option is active.");

        uint256 royaltyAmount = (localSalesRevenue * royaltyCOFS) / 1000;
        safeTransfer(partyA.wallet, royaltyAmount);
        emit calculate_royalty_local();
    }

    function calculateRoyaltyOther(uint256 otherSalesRevenue) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(!CRAProductionOption, "CRA Production Option is active.");

        uint256 royaltyAmount = (otherSalesRevenue * royaltyOther) / 1000;
        safeTransfer(partyA.wallet, royaltyAmount);
        emit calculate_royalty_other();
    }

    function validateProductionRate(uint256 actualProductionRate) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(actualProductionRate >= minProductionRate, "Production rate below minimum.");

        criticalCriterionMet = true;
        emit validate_production_rate();
    }


    function provideInsurance() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > executionDate, "Contract not yet executed.");
        insuranceProvided = true;
        emit provide_insurance();
    }

    function unilateralTerminationByCOFS(uint256 reimbursePartyBCost) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");

        safeTransfer(partyB.wallet, reimbursePartyBCost);
        currentState = State.terminated;
        emit unilateral_termination_by_cofs();
        emit StateTransition(State.active, State.terminated);

    }

}
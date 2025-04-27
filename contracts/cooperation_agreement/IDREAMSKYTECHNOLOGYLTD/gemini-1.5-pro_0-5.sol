pragma solidity ^0.8.0;

contract ContractAgreement {

    enum State { draft, active, expired, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        bool signed;
        uint256 revenue;
        address payable wallet;
        bool exitGracePeriodStatus;
        bool notifyChange;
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
    string public violationDetails;
    uint256 public violationDate;
    bool public competitorAdvertisement;
    bool public transferRequest;
    bool public transferApproval;
    uint256 public performanceBond;
    uint256 public violationCount;
    uint256 public totalRevenue;
    uint256 public badDebtRate;
    uint256 public feeCollectionRate;
    uint256 public loss;


    event StateTransition(State from, State to);
    event sign_agreement();
    event contract_renewal_check();
    event breach_advertisement();
    event business_change_notification();
    event transfer_contract();
    event revenue_settlement();
    event breach_contract();
    event make_payment();


    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA.name = "Dazzle Interactive Network Technologies Co., Ltd.";
        partyB.name = "Shenzhen iDreamSky Technology Co., Ltd.";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        effectivePeriod = 365 days;
        isRenewed = false;
        renewPeriod = 365 days;
        terminationNoticePeriod = 30 days;
        isTerminated = false;
        currentState = State.draft;
    }


    function safeTransfer(address payable _to, uint256 _value) internal {
        (bool success, ) = _to.call{value: _value}("");
        require(success, "Transfer failed.");
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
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
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function contractRenewalCheck(bool renewDecision) public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate && !isTerminated && !isRenewed, "Renewal conditions not met.");

        if (renewDecision) {
            isRenewed = true;
            endDate = endDate + renewPeriod;
        } else {
            currentState = State.expired;
            terminationDate = block.timestamp;
            isTerminated = true;
            emit StateTransition(State.active, State.expired);
        }
        emit contract_renewal_check();
    }

    function breachAdvertisement(bool competitorAdvertisement_) public {
        require(currentState == State.active, "Invalid state transition.");
        require(competitorAdvertisement_, "No breach detected.");

        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit breach_advertisement();
    }

    function businessChangeNotification(bool businessChange) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(businessChange, "No business change reported.");

        partyB.notifyChange = true;
        partyB.exitGracePeriodStatus = true;
        emit business_change_notification();
    }

    function transferContract(bool transferRequest_, bool transferApproval_, uint256 loss_) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(transferRequest_ && !transferApproval_, "Transfer conditions not met.");

        violationDate = block.timestamp;
        violationDetails = "Transfer without Party A's consent";
        isTerminated = true;
        safeTransfer(payable(partyA.wallet), loss_);
        emit transfer_contract();
    }

    function revenueSettlement(uint256 totalRevenue_, uint256 badDebtRate_, uint256 feeCollectionRate_) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(totalRevenue_ > 0, "Total revenue must be greater than 0.");

        if (feeCollectionRate_ > 15 * 10 ** 16) { // Assuming rates are provided as percentages with 2 decimals
            feeCollectionRate_ = 15 * 10 ** 16;
        }

        partyB.revenue = (totalRevenue_ * (10**18 - badDebtRate_ - feeCollectionRate_) * 70) / 10**20;
        partyA.revenue = (totalRevenue_ * (10**18 - badDebtRate_ - feeCollectionRate_) * 30) / 10**20;
        emit revenue_settlement();
    }

    function breachContract(bool violationOccurred) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(violationOccurred, "No violation occurred.");

        violationDetails = "Contract breach";
        performanceBond += 5000;
        violationCount += 1;

        if (violationCount >= 3) {
            isTerminated = true;
            terminationDate = block.timestamp;
            safeTransfer(payable(partyA.wallet), performanceBond);
            currentState = State.terminated;
            emit StateTransition(State.active, State.terminated);

        }
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit breach_contract();
    }
}
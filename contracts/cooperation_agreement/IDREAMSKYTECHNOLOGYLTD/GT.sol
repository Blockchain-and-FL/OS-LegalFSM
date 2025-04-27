// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractAgreement {

    enum State { draft, active, expired, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
        uint256 revenue;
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
    uint256 public badDebtRate; // Assuming these are percentages represented as integers (e.g., 10 represents 10%)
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
    event make_payment(); //added for completeness



    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA.name = "Dazzle Interactive Network Technologies Co., Ltd.";
        partyB.name = "Shenzhen iDreamSky Technology Co., Ltd.";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        effectivePeriod = 365 days;
        renewPeriod = 365 days;
        terminationNoticePeriod = 30 days;
        currentState = State.draft;
    }


    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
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

    function breachAdvertisement(bool competitorAdvertisementInput) public {
        require(currentState == State.active, "Invalid state transition.");
        require(competitorAdvertisementInput, "No breach detected.");

        violationDate = block.timestamp;
        violationDetails = "Advertising on competing platform";
        currentState = State.violated;
         emit breach_advertisement();
        emit StateTransition(State.active, State.violated);

    }

    function businessChangeNotification(bool businessChange) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(businessChange, "No business change reported.");

        partyB.notifyChange = true;
        partyB.exitGracePeriodStatus = true;
        emit business_change_notification();
    }


    function transferContract(bool transferRequestInput, bool transferApprovalInput, uint256 lossInput) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(transferRequestInput && !transferApprovalInput, "Transfer conditions not met.");


        violationDate = block.timestamp;
        violationDetails = "Transfer without Party A's consent";
        isTerminated = true;
        safeTransfer(partyA.wallet, lossInput);
         emit transfer_contract();

    }

    function revenueSettlement(uint256 totalRevenueInput, uint256 badDebtRateInput, uint256 feeCollectionRateInput) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(totalRevenueInput > 0, "Total revenue must be greater than 0.");

        if (feeCollectionRateInput > 15) {  // Direct comparison since they're represented as integers
            feeCollectionRate = 15; // Capping fee collection rate at 15%
        } else {
            feeCollectionRate = feeCollectionRateInput;
        }

        partyB.revenue = totalRevenueInput * (100 - badDebtRateInput - feeCollectionRate) * 70 / 10000; // Integer division, ensure consistent units
        partyA.revenue = totalRevenueInput * (100 - badDebtRateInput - feeCollectionRate) * 30 / 10000;


        emit revenue_settlement();
    }


    function breachContract(bool violationOccurred) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(violationOccurred, "No violation reported.");


        violationDetails = "Contract breach";
        performanceBond += 5000;
        violationCount += 1;

        if (violationCount >= 3) {
            isTerminated = true;
            terminationDate = block.timestamp;
            safeTransfer(partyA.wallet, performanceBond);

        }
        currentState = State.violated;
         emit breach_contract();
        emit StateTransition(State.active, State.violated);

    }

     function safeTransfer(address payable recipient, uint amount) internal {
        require(address(this).balance >= amount, "Insufficient balance.");
        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed.");
    }


}
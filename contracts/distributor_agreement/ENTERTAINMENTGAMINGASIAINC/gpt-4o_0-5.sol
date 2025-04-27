// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint public executionDate = 1106265600; // 2005-01-21 in UNIX timestamp
    uint public effectivePeriod = 5 * 365 days;
    uint public renewPeriod = 3 * 365 days;
    uint public terminationNoticePeriod = 90 days;
    uint public endDate;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public violationDate;
    uint public reportDate;
    uint public productReturnPeriod = 120 days;

    bool public isRenewed = false;
    bool public isTerminated = false;
    bool public exclusiveDistributionRights = false;
    bool public supplierObligationsMet = false;
    bool public distributorObligationsMet = false;
    bool public supplierChipMachineRestriction = true;
    bool public distributorPromotionEffort = false;
    bool public distributorThirdPartyProcurement = false;
    bool public employeeNonSolicitation = true;
    bool public IPUsageRights = false;

    string public exclusiveDistributionArea = "<specific_area>";
    string public violationDetails = "";

    event StateTransition(State from, State to);
    event SignAgreement();
    event ContractRenewalCheck();
    event NotifyTermination();
    event TerminateAgreement();
    event GrantExclusiveDistributionRights();
    event FulfillDistributorObligations();
    event PreventThirdPartyProcurement();
    event EnforceNonSolicitation();
    event GrantIPUsageRights();
    event UseIntellectualPropertyOutsideScope();
    event ReportDefectiveProducts();
    event ReturnDefectiveProducts();

    modifier onlyParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }

    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party("VendingData Corporation", _partyAWallet, false);
        partyB = Party("Technical Casino Supplies Ltd.", _partyBWallet, false);
        currentState = State.Draft;
    }

    function signAgreement() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            exclusiveDistributionArea = "<specific_area>";
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

        emit SignAgreement();
    }

    function contractRenewalCheck() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > endDate, "Contract not expired yet.");
        require(!isTerminated, "Contract is terminated.");
        require(!isRenewed, "Contract already renewed.");

        isRenewed = true;
        endDate += renewPeriod;
        emit ContractRenewalCheck();
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice period passed.");

        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate, "Contract already ended.");
        require(terminationNoticeDate != 0, "No termination notice given.");

        terminationDate = block.timestamp;
        isTerminated = true;
        exclusiveDistributionRights = false;
        currentState = State.Terminated;
        emit TerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function grantExclusiveDistributionRights() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        exclusiveDistributionRights = true;
        emit GrantExclusiveDistributionRights();
    }

    function fulfillDistributorObligations(bool distributorPurchasesMade) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(distributorPurchasesMade, "Distributor purchases not made.");

        distributorObligationsMet = true;
        distributorPromotionEffort = true;
        emit FulfillDistributorObligations();
    }

    function preventThirdPartyProcurement(bool thirdPartyProcurement) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(thirdPartyProcurement, "Third party procurement condition not met.");

        distributorThirdPartyProcurement = true;
        currentState = State.Violated;
        emit PreventThirdPartyProcurement();
        emit StateTransition(State.Active, State.Violated);
    }

    function enforceNonSolicitation(bool employeeSolicitation) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(employeeSolicitation, "Employee solicitation condition not met.");
        require(block.timestamp <= endDate + 3 * 365 days, "Non-solicitation period passed.");

        violationDate = block.timestamp;
        violationDetails = "hiring employees breach";
        currentState = State.Violated;
        emit EnforceNonSolicitation();
        emit StateTransition(State.Active, State.Violated);
    }

    function grantIPUsageRights(bool IPUsageRightsGranted) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(IPUsageRightsGranted, "IP usage rights not granted.");

        IPUsageRights = true;
        emit GrantIPUsageRights();
    }

    function useIntellectualPropertyOutsideScope(bool IPUsageCheck) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(!IPUsageCheck, "IP usage within scope.");

        violationDate = block.timestamp;
        violationDetails = "IP usage out of contract scope";
        currentState = State.Violated;
        emit UseIntellectualPropertyOutsideScope();
        emit StateTransition(State.Active, State.Violated);
    }

    function reportDefectiveProducts() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        reportDate = block.timestamp;
        emit ReportDefectiveProducts();
    }

    function returnDefectiveProducts(bool defectiveProduct) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(defectiveProduct, "No defective product.");
        require(block.timestamp <= reportDate + productReturnPeriod, "Product return period passed.");

        emit ReturnDefectiveProducts();
    }
}
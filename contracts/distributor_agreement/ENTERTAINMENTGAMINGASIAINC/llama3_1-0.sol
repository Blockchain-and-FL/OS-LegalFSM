pragma solidity ^0.8.0;

contract VendingMachineContract {
    enum State { draft, active, terminated, violated }
    enum Party { partyA, partyB }

    address public partyAwallet;
    address public partyBwallet;

    string public partyAname;
    string public partyBname;

    bool public partyAsigned;
    bool public partyBsigned;


    uint public executionDate;
    uint public effectivePeriod;
    bool public isRenewed;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    string public violationDetails;
    uint public violationDate;
    bool public isTerminated;

    string public exclusiveDistributionArea;
    bool public exclusiveDistributionRights;
    bool public supplierObligationsMet;
    bool public distributorObligationsMet;
    bool public supplierChipMachineRestriction;
    bool public distributorPromotionEffort;
    bool public distributorThirdPartyProcurement;
    bool public employeeNonSolicitation;
    bool public IPUsageRights;
    uint public productReturnPeriod;
    uint public customerWarrantyPeriod;
    uint public reportDate;

    mapping (address => bool) public hasSigned;

    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event grant_exclusive_distribution_rights();
    event fulfill_distributor_obligations();
    event prevent_third_party_procurement();
    event enforce_non_solicitation();
    event grant_ip_usage_rights();
    event use_intellectual_property_outside_scope();
    event report_defective_products();
    event return_defective_products();
    event StateTransition(State, State);

    modifier onlyParty(Party party) {
        require(msg.sender == party == Party.partyA ? partyAwallet : partyBwallet, "Unauthorized party.");
        _;
    }

    constructor() {
        partyAname = "VendingData Corporation";
        partyBname = "Technical Casino Supplies Ltd.";
        executionDate = 1642726400; // 2005-01-21
        effectivePeriod = 1825 days; // 5 years
        renewPeriod = 1095 days; // 3 years
        terminationNoticePeriod = 90 days;
        productReturnPeriod = 120 days;
        customerWarrantyPeriod = 180 days;
    }

    function signAgreement() public {
        require(state == State.draft, "Invalid state transition.");
        if (msg.sender == partyAwallet) {
            partyAsigned = true;
        } else if (msg.sender == partyBwallet) {
            partyBsigned = true;
        }
        if (partyAsigned && partyBsigned) {
            uint endDate = executionDate + effectivePeriod;
            exclusiveDistributionArea = "<specific_area>";
        }
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck() public {
        require(state == State.active, "Invalid state transition.");
        require(block.timestamp > endDate, "Contract not yet due for renewal.");
        require(!isTerminated, "Contract already terminated.");
        require(!isRenewed, "Contract already renewed.");
        isRenewed = true;
        endDate += renewPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public onlyParty(Party.Either) {
        require(state == State.active, "Invalid state transition.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late to notify termination.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(state == State.active, "Invalid state transition.");
        require(block.timestamp < endDate, "Contract already terminated.");
        require(terminationNoticeDate != 0, "Termination notice not yet sent.");
        terminationDate = block.timestamp;
        isTerminated = true;
        exclusiveDistributionRights = false;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function grantExclusiveDistributionRights() public onlyParty(Party.partyB) {
        require(state == State.active, "Invalid state transition.");
        exclusiveDistributionRights = true;
        // allow partyB to sell, rent, lease, service, and maintain products in exclusiveDistributionArea
        // prohibit partyA from selling products in exclusiveDistributionArea without partyB consent
        emit grant_exclusive_distribution_rights();
    }

    function fulfillDistributorObligations(bool distributorPurchasesMade) public onlyParty(Party.partyB) {
        require(state == State.active, "Invalid state transition.");
        require(distributorPurchasesMade, "Distributor obligations not met.");
        distributorObligationsMet = true;
        distributorPromotionEffort = true;
        emit fulfill_distributor_obligations();
    }

    function preventThirdPartyProcurement(bool thirdPartyProcurement) public onlyParty(Party.partyB) {
        require(state == State.active, "Invalid state transition.");
        require(thirdPartyProcurement, "Third party procurement not detected.");
        // prohibit partyB from purchasing products from third parties, except in specific circumstances
        emit prevent_third_party_procurement();
        emit StateTransition(State.active, State.violated);
    }

    function enforceNonSolicitation(bool employeeSolicitation) public onlyParty(Party.Either) {
        require(state == State.active, "Invalid state transition.");
        require(employeeSolicitation, "Employee solicitation not detected.");
        require(block.timestamp < endDate + 3 * 365 days, "Solicitation too late.");
        violationDate = block.timestamp;
        violationDetails = "hiring employees breach";
        emit enforce_non_solicitation();
        emit StateTransition(State.active, State.violated);
    }

    function grantIPUsageRights(bool IPUsageRightsGranted) public onlyParty(Party.partyB) {
        require(state == State.active, "Invalid state transition.");
        require(IPUsageRightsGranted, "IP usage rights not granted.");
        IPUsageRights = true;
        // grant partyB non-exclusive, non-transferable rights to use partyA's trademarks, logos, and promotional materials
        emit grant_ip_usage_rights();
    }

    function useIntellectualPropertyOutsideScope(bool IPUsageCheck) public onlyParty(Party.Either) {
        require(state == State.active, "Invalid state transition.");
        require(!IPUsageCheck, "IP usage within scope.");
        violationDate = block.timestamp;
        violationDetails = "IP usage out of contract scope";
        emit use_intellectual_property_outside_scope();
        emit StateTransition(State.active, State.violated);
    }

    function reportDefectiveProducts() public onlyParty(Party.partyB) {
        require(state == State.active, "Invalid state transition.");
        reportDate = block.timestamp;
        emit report_defective_products();
    }

    function returnDefectiveProducts(bool defectiveProduct) public onlyParty(Party.partyB) {
        require(state == State.active, "Invalid state transition.");
        require(defectiveProduct, "Product not defective.");
        require(block.timestamp < reportDate + productReturnPeriod, "Return period expired.");
        // return defective products to partyA
        emit return_defective_products();
    }
}

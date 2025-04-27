pragma solidity ^0.8.0;

contract VendingMachineAgreement {
    enum State { draft, active, terminated, violated, completed }
    State public currentState;

    address public partyA;
    address public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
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
    uint public endDate;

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
    event StateTransition(State from, State to);

    constructor() {
        partyAName = "VendingData Corporation";
        partyBName = "Technical Casino Supplies Ltd.";
        partyASigned = false;
        partyBSigned = false;
        executionDate = 1642713600; // 2005-01-21
        effectivePeriod = 5 * 365 days;
        isRenewed = false;
        renewPeriod = 3 * 365 days;
        terminationNoticePeriod = 90 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        violationDetails = "";
        violationDate = 0;
        isTerminated = false;
        exclusiveDistributionArea = "<specific_area>";
        exclusiveDistributionRights = false;
        supplierObligationsMet = false;
        distributorObligationsMet = false;
        supplierChipMachineRestriction = true;
        distributorPromotionEffort = false;
        distributorThirdPartyProcurement = false;
        employeeNonSolicitation = true;
        IPUsageRights = false;
        productReturnPeriod = 120 days;
        customerWarrantyPeriod = 6 * 30 days;
        reportDate = 0;
        endDate = 0;
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            endDate = executionDate + effectivePeriod;
            exclusiveDistributionArea = "<specific_area>";
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated && !isRenewed, "Invalid state transition.");
        isRenewed = true;
        endDate += renewPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Invalid state transition.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Invalid state transition.");
        terminationDate = block.timestamp;
        isTerminated = true;
        exclusiveDistributionRights = false;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function grantExclusiveDistributionRights() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        exclusiveDistributionRights = true;
        // allow partyB to sell, rent, lease, service, and maintain products in exclusiveDistributionArea
        // prohibit partyA from selling products in exclusiveDistributionArea without partyB consent
        emit grant_exclusive_distribution_rights();
    }

    function fulfillDistributorObligations(bool distributorPurchasesMade) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(distributorPurchasesMade, "Invalid input.");
        distributorObligationsMet = true;
        distributorPromotionEffort = true;
        emit fulfill_distributor_obligations();
    }

    function preventThirdPartyProcurement(bool thirdPartyProcurement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(thirdPartyProcurement, "Invalid input.");
        // prohibit partyB from purchasing products from third parties, except in specific circumstances
        currentState = State.violated;
        emit prevent_third_party_procurement();
        emit StateTransition(State.active, State.violated);
    }

    function enforceNonSolicitation(bool employeeSolicitation) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(employeeSolicitation && block.timestamp < endDate + 3 * 365 days, "Invalid input.");
        violationDate = block.timestamp;
        violationDetails = "hiring employees breach";
        currentState = State.violated;
        emit enforce_non_solicitation();
        emit StateTransition(State.active, State.violated);
    }

    function grantIPUsageRights(bool IPUsageRightsGranted) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(IPUsageRightsGranted, "Invalid input.");
        IPUsageRights = true;
        // grant partyB non-exclusive, non-transferable rights to use partyA's trademarks, logos, and promotional materials
        emit grant_ip_usage_rights();
    }

    function useIntellectualPropertyOutsideScope(bool IPUsageCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!IPUsageCheck, "Invalid input.");
        violationDate = block.timestamp;
        violationDetails = "IP usage out of contract scope";
        currentState = State.violated;
        emit use_intellectual_property_outside_scope();
        emit StateTransition(State.active, State.violated);
    }

    function reportDefectiveProducts() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        reportDate = block.timestamp;
        emit report_defective_products();
    }

    function returnDefectiveProducts(bool defectiveProduct) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(defectiveProduct && block.timestamp < reportDate + productReturnPeriod, "Invalid input.");
        // return defective products to partyA
        emit return_defective_products();
    }
}

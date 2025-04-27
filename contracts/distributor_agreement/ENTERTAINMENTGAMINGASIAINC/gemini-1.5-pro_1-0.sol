pragma solidity ^0.8.0;

contract DistributionAgreement {

    enum State { draft, active, terminated, violated }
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
    string public violationDetails;
    uint256 public violationDate;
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
    uint256 public productReturnPeriod;
    uint256 public customerWarrantyPeriod;
    uint256 public reportDate;


    event StateTransition(State from, State to);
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
    event make_payment();


    constructor(address payable _partyA, address payable _partyB) {
        partyA.name = "VendingData Corporation";
        partyB.name = "Technical Casino Supplies Ltd.";
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
        executionDate = 1106188800; //"2005-01-21"
        effectivePeriod = 5 * 365 days;
        renewPeriod = 3 * 365 days;
        terminationNoticePeriod = 90 days;
        productReturnPeriod = 120 days;
        customerWarrantyPeriod = 6 * 30 days;
        exclusiveDistributionArea = "<specific_area>";
        supplierChipMachineRestriction = true;
        employeeNonSolicitation = true;


        currentState = State.draft;
    }



    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            exclusiveDistributionArea = "<specific_area>";
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();

    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated && !isRenewed, "Renewal conditions not met.");

        isRenewed = true;
        endDate = endDate + renewPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late for termination notice.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Termination conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        exclusiveDistributionRights = false;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function grantExclusiveDistributionRights() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        exclusiveDistributionRights = true;
        // Allow partyB to sell, rent, lease, service, and maintain products in exclusiveDistributionArea
        // Prohibit partyA from selling products in exclusiveDistributionArea without partyB consent (This requires off-chain enforcement)
        emit grant_exclusive_distribution_rights();
    }

    function fulfillDistributorObligations(bool distributorPurchasesMade) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(distributorPurchasesMade, "Distributor obligations not met.");

        distributorObligationsMet = true;
        distributorPromotionEffort = true;
        emit fulfill_distributor_obligations();
    }

    function preventThirdPartyProcurement(bool thirdPartyProcurement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(thirdPartyProcurement, "Third-party procurement occurred.");


        currentState = State.violated;
        emit prevent_third_party_procurement();
        emit StateTransition(State.active, State.violated);

    }


    function enforceNonSolicitation(bool employeeSolicitation) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(employeeSolicitation && block.timestamp < endDate + 3 * 365 days, "Non-solicitation not violated.");

        violationDate = block.timestamp;
        violationDetails = "hiring employees breach";
        currentState = State.violated;
        emit enforce_non_solicitation();
        emit StateTransition(State.active, State.violated);

    }

    function grantIPUsageRights(bool IPUsageRightsGranted) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(IPUsageRightsGranted, "IP usage rights not granted.");

        //Grant partyB non-exclusive, non-transferable rights (This requires off-chain enforcement)
        IPUsageRights = true;
        emit grant_ip_usage_rights();

    }

    function useIntellectualPropertyOutsideScope(bool IPUsageCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(!IPUsageCheck, "IP usage outside of contract scope.");

        violationDate = block.timestamp;
        violationDetails = "IP usage out of contract scope";
        currentState = State.violated;
        emit use_intellectual_property_outside_scope();
         emit StateTransition(State.active, State.violated);
    }



    function reportDefectiveProducts() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        reportDate = block.timestamp;
        emit report_defective_products();
    }

    function returnDefectiveProducts(bool defectiveProduct) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(defectiveProduct && block.timestamp <= reportDate + productReturnPeriod, "Cannot return products.");


        // Return defective products to partyA  (This requires off-chain enforcement)
        emit return_defective_products();

    }


    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}
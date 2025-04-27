// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint public executionDate;
    uint public endDate;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public violationDate;
    uint public reportDate;

    bool public isRenewed;
    bool public isTerminated;
    bool public exclusiveDistributionRights;
    bool public supplierObligationsMet;
    bool public distributorObligationsMet;
    bool public distributorPromotionEffort;
    bool public distributorThirdPartyProcurement;
    bool public employeeNonSolicitation;
    bool public IPUsageRights;

    string public exclusiveDistributionArea;
    string public violationDetails;

    // Periods
    uint public effectivePeriod;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    uint public productReturnPeriod;
    uint public customerWarrantyPeriod;

    event AgreementSigned(string party);
    event StateTransition(State fromState, State toState);
    event GrantExclusiveDistributionRights(string area);
    event ViolationOccurred(string details);

    constructor(address _partyA, address _partyB) {
        partyA = Party("VendingData Corporation", _partyA, false);
        partyB = Party("Technical Casino Supplies Ltd.", _partyB, false);
        executionDate = 1106265600; // 2005-01-21
        effectivePeriod = 5 * 365 days;
        renewPeriod = 3 * 365 days;
        terminationNoticePeriod = 90 days;
        productReturnPeriod = 120 days;
        customerWarrantyPeriod = 6 * 30 days;
        exclusiveDistributionArea = "<specific_area>";
        employeeNonSolicitation = true;
        supplierObligationsMet = false;
        distributorObligationsMet = false;
        supplierChipMachineRestriction = true;
        distributorPromotionEffort = false;
        distributorThirdPartyProcurement = false;
        IPUsageRights = false;
        isTerminated = false;
        isRenewed = false;
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
            emit AgreementSigned(partyA.name);
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
            emit AgreementSigned(partyB.name);
        } else {
            revert("Unauthorized signer.");
        }

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state for renewal check.");
        require(block.timestamp > endDate, "Contract period not ended yet.");
        require(!isTerminated, "Contract already terminated.");
        require(!isRenewed, "Contract already renewed.");

        isRenewed = true;
        endDate += renewPeriod;
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state for termination notice.");
        require(block.timestamp <= endDate - terminationNoticePeriod, "Termination notice period passed.");

        if (msg.sender == partyA.wallet || msg.sender == partyB.wallet) {
            terminationNoticeDate = block.timestamp;
        } else {
            revert("Unauthorized notifier.");
        }
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state to terminate agreement.");
        require(block.timestamp <= endDate, "Contract period already ended.");
        require(terminationNoticeDate != 0, "No termination notice given.");

        terminationDate = block.timestamp;
        isTerminated = true;
        exclusiveDistributionRights = false;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
    }

    function grantExclusiveDistributionRights() public {
        require(currentState == State.active, "Invalid state to grant rights.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        exclusiveDistributionRights = true;
        emit GrantExclusiveDistributionRights(exclusiveDistributionArea);
    }

    function fulfillDistributorObligations(bool distributorPurchasesMade) public {
        require(currentState == State.active, "Invalid state for fulfilling obligations.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(distributorPurchasesMade, "Condition not met.");

        distributorObligationsMet = true;
        distributorPromotionEffort = true;
    }

    function preventThirdPartyProcurement(bool thirdPartyProcurement) public {
        require(currentState == State.active, "Invalid state for action.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(thirdPartyProcurement, "Condition not met.");

        distributorThirdPartyProcurement = true;
        violationDetails = "Third-party procurement not permitted.";
        currentState = State.violated;
        emit ViolationOccurred(violationDetails);
        emit StateTransition(State.active, State.violated);
    }

    function enforceNonSolicitation(bool employeeSolicitation) public {
        require(currentState == State.active, "Invalid state for non-solicitation.");
        require(employeeSolicitation, "Condition not met.");
        require(block.timestamp <= endDate + 3 * 365 days, "Non-solicitation period passed.");

        violationDate = block.timestamp;
        violationDetails = "Hiring employees breach";
        currentState = State.violated;
        emit ViolationOccurred(violationDetails);
        emit StateTransition(State.active, State.violated);
    }

    function grantIPUsageRights(bool IPUsageRightsGranted) public {
        require(currentState == State.active, "Invalid state for IP rights grant.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(IPUsageRightsGranted, "Condition not met.");

        IPUsageRights = true;
    }

    function useIntellectualPropertyOutsideScope(bool IPUsageCheck) public {
        require(currentState == State.active, "Invalid state for IP usage check.");
        require(!IPUsageCheck, "Condition should not be met.");

        violationDate = block.timestamp;
        violationDetails = "IP usage out of contract scope";
        currentState = State.violated;
        emit ViolationOccurred(violationDetails);
        emit StateTransition(State.active, State.violated);
    }

    function reportDefectiveProducts() public {
        require(currentState == State.active, "Invalid state for reporting.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        reportDate = block.timestamp;
    }

    function returnDefectiveProducts(bool defectiveProduct) public {
        require(currentState == State.active, "Invalid state for returning products.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(defectiveProduct, "Condition not met.");
        require(block.timestamp <= reportDate + productReturnPeriod, "Return period has passed.");

        // Logic to handle returned products to partyA
    }
}
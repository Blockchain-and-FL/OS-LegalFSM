// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    struct Party {
        string name;
        bool signed;
    }

    enum State { Draft, Active, Terminated, Violated }

    Party public partyA;
    Party public partyB;
    
    State public state;
    
    uint256 public executionDate;
    uint256 public effectivePeriod;
    uint256 public endDate;
    uint256 public renewPeriod;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    string public violationDetails;
    uint256 public violationDate;
    bool public isTerminated;
    bool public isRenewed;
    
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
    uint256 public reportDate;

    event AgreementSigned(string partyName);
    event AgreementRenewed();
    event TerminationNoticeGiven();
    event AgreementTerminated();
    event ExclusiveDistributionGranted();
    event DistributorObligationsFulfilled();
    event ThirdPartyProcurementProhibited();
    event NonSolicitationEnforced(string violationDetails);
    event IPUsageRightsGranted();
    event IPUsageViolation(string violationDetails);
    event DefectiveProductsReported();
    event DefectiveProductsReturned();

    modifier onlyInState(State _state) {
        require(state == _state, "Invalid state");
        _;
    }

    modifier eitherParty() {
        require(msg.sender == address(partyA) || msg.sender == address(partyB), "Not authorized action");
        _;
    }

    constructor() {
        partyA = Party("VendingData Corporation", false);
        partyB = Party("Technical Casino Supplies Ltd.", false);
        state = State.Draft;
        executionDate = 1106275200; // equivalent to 2005-01-21 in UNIX timestamp
        effectivePeriod = 5 * 365 days;
        renewPeriod = 3 * 365 days;
        terminationNoticePeriod = 90 days;
        productReturnPeriod = 120 days;
        employeeNonSolicitation = true;
        supplierChipMachineRestriction = true;
        exclusiveDistributionArea = "<specific_area>";
    }

    function signAgreement() external onlyInState(State.Draft) eitherParty {
        if (msg.sender == address(partyA)) {
            partyA.signed = true;
            emit AgreementSigned(partyA.name);
        }
        if (msg.sender == address(partyB)) {
            partyB.signed = true;
            emit AgreementSigned(partyB.name);
        }
        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            state = State.Active;
        }
    }

    function contractRenewalCheck() external onlyInState(State.Active) {
        require(block.timestamp > endDate && !isTerminated && !isRenewed, "Renewal conditions not met");
        isRenewed = true;
        endDate += renewPeriod;
        emit AgreementRenewed();
    }

    function notifyTermination() external onlyInState(State.Active) eitherParty {
        require(block.timestamp + terminationNoticePeriod <= endDate, "Termination notice period expired");
        terminationNoticeDate = block.timestamp;
        emit TerminationNoticeGiven();
    }

    function terminateAgreement() external onlyInState(State.Active) eitherParty {
        require(block.timestamp <= endDate && terminationNoticeDate != 0, "Termination conditions not met");
        terminationDate = block.timestamp;
        isTerminated = true;
        exclusiveDistributionRights = false;
        state = State.Terminated;
        emit AgreementTerminated();
    }

    function grantExclusiveDistributionRights() external onlyInState(State.Active) {
        require(msg.sender == address(partyB), "Not authorized to grant rights");
        exclusiveDistributionRights = true;
        emit ExclusiveDistributionGranted();
    }

    function fulfillDistributorObligations(bool distributorPurchasesMade) external onlyInState(State.Active) {
        require(msg.sender == address(partyB) && distributorPurchasesMade, "Obligations not fulfilled");
        distributorObligationsMet = true;
        distributorPromotionEffort = true;
        emit DistributorObligationsFulfilled();
    }

    function preventThirdPartyProcurement(bool thirdPartyProcurement) external onlyInState(State.Active) {
        require(msg.sender == address(partyB) && thirdPartyProcurement, "Procurement conditions not met");
        distributorThirdPartyProcurement = true;
        state = State.Violated;
        emit ThirdPartyProcurementProhibited();
    }

    function enforceNonSolicitation(bool employeeSolicitation) external onlyInState(State.Active) eitherParty {
        require(employeeSolicitation && block.timestamp < endDate + 3 * 365 days, "Non-solicitation conditions not met");
        violationDate = block.timestamp;
        violationDetails = "hiring employees breach";
        state = State.Violated;
        emit NonSolicitationEnforced(violationDetails);
    }

    function grantIPUsageRights(bool IPUsageRightsGranted) external onlyInState(State.Active) {
        require(msg.sender == address(partyB) && IPUsageRightsGranted, "Cannot grant IP usage rights");
        IPUsageRights = true;
        emit IPUsageRightsGranted();
    }

    function useIntellectualPropertyOutsideScope(bool IPUsageCheck) external onlyInState(State.Active) eitherParty {
        require(!IPUsageCheck, "IP usage out of contract scope");
        violationDate = block.timestamp;
        violationDetails = "IP usage out of contract scope";
        state = State.Violated;
        emit IPUsageViolation(violationDetails);
    }

    function reportDefectiveProducts() external onlyInState(State.Active) {
        require(msg.sender == address(partyB), "Not authorized to report defects");
        reportDate = block.timestamp;
        emit DefectiveProductsReported();
    }

    function returnDefectiveProducts(bool defectiveProduct) external onlyInState(State.Active) {
        require(msg.sender == address(partyB) && defectiveProduct && block.timestamp <= reportDate + productReturnPeriod, "Cannot return defective products");
        emit DefectiveProductsReturned();
    }
}

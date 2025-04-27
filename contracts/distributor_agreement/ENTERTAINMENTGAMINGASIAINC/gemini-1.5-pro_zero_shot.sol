pragma solidity ^0.8.0;

contract DistributionAgreement {

    struct Party {
        string name;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public effectivePeriod = 5 * 365 days;
    bool public isRenewed;
    uint256 public renewPeriod = 3 * 365 days;
    uint256 public terminationNoticePeriod = 90 days;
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
    uint256 public productReturnPeriod = 120 days;
    uint256 public customerWarrantyPeriod = 6 * 30 days;
    uint256 public reportDate;


    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    constructor() {
        partyA.name = "VendingData Corporation";
        partyB.name = "Technical Casino Supplies Ltd.";
        executionDate = 1106195200; //"2005-01-21" as a unix timestamp
        exclusiveDistributionArea = "<specific_area>";
        supplierChipMachineRestriction = true;
        employeeNonSolicitation = true;
        currentState = State.Draft;
    }


    modifier onlyParty(string memory _partyName) {
        require(
            keccak256(bytes(msg.sender)) == keccak256(bytes(partyA.name)) ||
            keccak256(bytes(msg.sender)) == keccak256(bytes(partyB.name)),
            "Only parties to the contract can call this function."
        );
         _;
    }




    function signAgreement() external onlyParty(msg.sender) {
        require(currentState == State.Draft, "Agreement is not in draft state.");

        if (keccak256(bytes(msg.sender)) == keccak256(bytes(partyA.name))) {
            partyA.signed = true;
        } else if (keccak256(bytes(msg.sender)) == keccak256(bytes(partyB.name))) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
        }
    }

    function contractRenewalCheck() external {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp >= endDate && !isTerminated && !isRenewed, "Renewal conditions not met.");

        isRenewed = true;
        endDate = endDate + renewPeriod;
    }

    function notifyTermination() external onlyParty(msg.sender) {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late to notify termination.");

        terminationNoticeDate = block.timestamp;
    }

    function terminateAgreement() external onlyParty(msg.sender) {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Termination conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        exclusiveDistributionRights = false;
        currentState = State.Terminated;
    }

    function grantExclusiveDistributionRights() external onlyParty(partyB.name) {
        require(currentState == State.Active, "Agreement is not active.");

        exclusiveDistributionRights = true;
        // Other actions (allow/prohibit) are out of scope for Solidity and would be handled off-chain.
    }

    function fulfillDistributorObligations(bool _distributorPurchasesMade) external onlyParty(partyB.name) {
        require(currentState == State.Active, "Agreement is not active.");
        require(_distributorPurchasesMade, "Distributor purchases not made.");

        distributorObligationsMet = true;
        distributorPromotionEffort = true;
    }

    function preventThirdPartyProcurement(bool _thirdPartyProcurement) external onlyParty(partyB.name) {
        require(currentState == State.Active, "Agreement is not active.");
        require(_thirdPartyProcurement, "Third party procurement not detected.");

        currentState = State.Violated;
       // Other actions (prohibit) are out of scope for Solidity and would be handled off-chain.
    }

    function enforceNonSolicitation(bool _employeeSolicitation) external onlyParty(msg.sender) {
        require(currentState == State.Active, "Agreement is not active.");
        require(_employeeSolicitation && block.timestamp < endDate + 3 * 365 days, "Non-solicitation conditions not met.");

        violationDate = block.timestamp;
        violationDetails = "hiring employees breach";
        currentState = State.Violated;

    }


    function grantIPUsageRights(bool _IPUsageRightsGranted) external onlyParty(partyB.name) {
        require(currentState == State.Active, "Agreement is not active.");
        require(_IPUsageRightsGranted, "IP usage rights not granted.");
        IPUsageRights = true;
        //Other actions (grant) would be handled off chain.
    }

    function useIntellectualPropertyOutsideScope(bool _IPUsageCheck) external onlyParty(msg.sender) {
        require(currentState == State.Active, "Agreement is not active.");
        require(!_IPUsageCheck, "IP usage within scope.");

        violationDate = block.timestamp;
        violationDetails = "IP usage out of contract scope";
        currentState = State.Violated;
    }

    function reportDefectiveProducts() external onlyParty(partyB.name) {
        require(currentState == State.Active, "Agreement is not active.");

        reportDate = block.timestamp;
    }

    function returnDefectiveProducts(bool _defectiveProduct) external onlyParty(partyB.name) {
        require(currentState == State.Active, "Agreement is not active.");
        require(_defectiveProduct && block.timestamp <= reportDate + productReturnPeriod, "Return conditions not met.");

        //Other actions (return) would be handled off chain.
    }


}
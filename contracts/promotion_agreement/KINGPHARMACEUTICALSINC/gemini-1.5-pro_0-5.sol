pragma solidity ^0.8.0;

contract ContractAgreement {

    enum State { draft, active, terminated, violated, expired }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }
    Party public partyA;
    Party public partyB;

    address payable public auditor;
    uint256 public executionDate;
    uint256 public effectivePeriod;
    bool public isRenewed;
    uint256 public endDate;
    uint256 public renewPeriod;
    uint256 public renewNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public exclusiveOptionDeadline;
    bool public licenseGranted;
    uint256 public evaluationPeriod;
    uint256[] public PDEQuarterlyStatus; // Consider using a more descriptive struct for PDE data
    uint256 public lastPdeDate;
    string public violationDetails;
    uint256 public violationDate;
    bool public isTerminated;
    string public territory;
    bool public auditErrors;
    bool public transferRights;
    bool public failSupply;
    uint256 public salesRoyalty;
    uint256[2] public salePercentages;


    constructor() {
        partyA.name = "Depomed, Inc.";
        partyB.name = "King Pharmaceuticals, Inc.";
        effectivePeriod = 5 * 365 days;
        renewPeriod = 12 * 30 days;
        renewNoticePeriod = 120 days;
        evaluationPeriod = 30 days;
        territory = "Defined Territory";
        salePercentages = [50, 50]; // Initialize as percentages (e.g., [50, 50] for 50%/50%)

        currentState = State.draft;
    }

    function setPartyWallets(address payable _partyA, address payable _partyB) public {
        require(currentState == State.draft, "Can only set wallets in draft state.");
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
    }

     function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }



    event sign_agreement();
    event contract_renewal_check();
    event pde_record();
    event pde_violation_check();
    event audit_records();
    event grant_license();
    event transfer_production();
    event post_termination_royalty();
    event brand_infringement();
    event StateTransition(State from, State to);

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            exclusiveOptionDeadline = executionDate + 180 days;
            endDate = executionDate + effectivePeriod;
            lastPdeDate = executionDate + 90 days;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function contractRenewalCheck(bool isRenewNotice) public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= endDate - renewNoticePeriod && block.timestamp <= endDate, "Not within renewal notice period.");

        if (isRenewNotice) {
            isRenewed = true;
            endDate = endDate + renewPeriod;
            emit contract_renewal_check();
        } else {
            currentState = State.expired;
            emit StateTransition(State.active, State.expired);
        }
    }

    function pdeRecord(uint256 _PDERequirementPerSeason) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp >= lastPdeDate, "Not time to record PDE yet.");

        PDEQuarterlyStatus.push(_PDERequirementPerSeason);
        lastPdeDate = lastPdeDate + 90 days;
        emit pde_record();
    }


    function pdeViolationCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(PDEQuarterlyStatus.length >= 6, "Not enough PDE records.");

        uint256 failures = 0;
        for (uint256 i = PDEQuarterlyStatus.length - 6; i < PDEQuarterlyStatus.length; i++) {
            if (PDEQuarterlyStatus[i] == 0) { // Assuming 0 represents failure.  Adjust if needed
                failures++;
            }
        }


        if (failures >= 3) {
            violationDate = block.timestamp;
            violationDetails = "PDE requirements failed in 3 of the last 6 quarters";
            currentState = State.violated;
            emit StateTransition(State.active, State.violated);
            emit pde_violation_check();
        }
    }


    function auditRecords(uint256 auditFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(auditErrors, "No audit errors reported.");

        violationDetails = "Audit discrepancies over 5%";
        violationDate = block.timestamp;

        safeTransfer(payable(auditor), auditFee); // Transfer audit fee

        emit audit_records();
    }

    function grantLicense() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < exclusiveOptionDeadline, "Exclusive option deadline passed.");

        licenseGranted = true;
        emit grant_license();
    }

    function transferProduction(bool _failSupply) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(_failSupply == true, "Supply is not failing.");

        transferRights = true;
        violationDetails = "Production rights transferred due to supply delay";
        emit transfer_production();
    }


    function postTerminationRoyalty(uint256 _salesRoyalty, uint256[2] memory _salePercentages) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");


        salePercentages = _salePercentages;
        safeTransfer(partyA.wallet, _salesRoyalty * _salePercentages[0] / 100); // Using /100 to handle percentages
        safeTransfer(partyB.wallet, _salesRoyalty * _salePercentages[1] / 100);

        emit post_termination_royalty();
    }


    function brandInfringement(bool _brandInfringement) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(_brandInfringement == true, "No brand infringement reported.");


        violationDetails = "Trademark usage post-termination";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit StateTransition(State.terminated, State.violated);
        emit brand_infringement();

    }

    // Helper functions to transition to terminated state (you'll need to define the conditions for these transitions)
    function terminateContract() public { // Example termination function
        // Add your termination logic and conditions here
        currentState = State.terminated;
        emit StateTransition(currentState, State.terminated); // Emit the state transition event
    }


}
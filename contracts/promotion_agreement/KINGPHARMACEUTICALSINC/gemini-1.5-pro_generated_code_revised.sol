pragma solidity ^0.8.0;

contract LicenseAgreement {

    enum State { draft, active, terminated, violated, expire }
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
    uint256[] public PDEQuarterlyStatus; // Example: 0 represents failure, 1 represents success
    string public violationDetails;
    uint256 public violationDate;
    bool public isTerminated;  // Added to track termination explicitly
    string public territory;
    bool public auditErrors;
    bool public transferRights;
    bool public failSupply; // Added for clarity
    uint256 public salesRoyalty;
    uint256[2] public salePercentages;
    uint256 public lastPdeDate;

    event StateTransition(State from, State to);
    event sign_agreement();
    event contract_renewal_check();
    event pde_record();
    event pde_violation_check();
    event audit_records();
    event grant_license();
    event transfer_production();
    event post_termination_royalty();
    event brand_infringement();
    event make_payment(); // Included for completeness


    constructor(address payable _partyA, address payable _partyB, address payable _auditor) {
        partyA.name = "Depomed, Inc.";
        partyB.name = "King Pharmaceuticals, Inc.";
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
        auditor=_auditor;
        effectivePeriod = 5 * 365 days;
        renewPeriod = 12 * 30 days;
        renewNoticePeriod = 120 days;
        evaluationPeriod = 30 days;
        territory = "Defined Territory";
        salePercentages = [5000, 5000]; // Represent percentages as basis points (e.g., 50% = 5000)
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
           currentState = State.expire;
           emit StateTransition(State.active, State.expire);
           emit contract_renewal_check();
        }
    }

    function pdeRecord(uint256 _PDERequirement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp >= lastPdeDate, "Not time to record PDE yet.");

        PDEQuarterlyStatus.push(_PDERequirement);
        lastPdeDate = lastPdeDate + 90 days;
        emit pde_record();
    }


 function pdeViolationCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(PDEQuarterlyStatus.length >= 6, "Not enough PDE records."); // Ensure at least 6 quarters of data

        uint256 failures = 0;
        for (uint256 i = PDEQuarterlyStatus.length - 6; i < PDEQuarterlyStatus.length; i++) {
            if (PDEQuarterlyStatus[i] == 0) {
                failures++;
            }
        }

        if(failures >= 3){
        violationDate = block.timestamp;
        violationDetails = "PDE requirements failed in 3 of the last 6 quarters";
        currentState = State.violated;
        emit pde_violation_check();
        emit StateTransition(State.active, State.violated);
        }
    }


    function auditRecords(uint256 auditFee) public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(auditErrors, "No audit errors reported.");

        violationDetails = "Audit discrepancies over 5%";
        violationDate = block.timestamp;
         transferTo(payable(auditor), auditFee); // Assuming auditor's address is set
        emit audit_records();
    }

    function grantLicense() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < exclusiveOptionDeadline, "Exclusive option deadline passed.");

        licenseGranted = true;
        emit grant_license();
    }

    function transferProduction(bool _failSupply) public {  // Use bool for failSupply
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(_failSupply, "Supply is not failing."); // Check if failSupply is true

        transferRights = true;
        violationDetails = "Production rights transferred due to supply delay";
        emit transfer_production();
    }


    function postTerminationRoyalty(uint256 _salesRoyalty, uint256[2] memory _salePercentages) public payable {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");

        salePercentages = _salePercentages;
        transferTo(partyA.wallet, _salesRoyalty * salePercentages[0] / 10000);  // Divide by basis points
        transferTo(partyB.wallet, _salesRoyalty * salePercentages[1] / 10000);  // Divide by basis points
        emit post_termination_royalty();

    }


    function brandInfringement(bool brandInfringement_) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(brandInfringement_, "No brand infringement reported.");

        violationDetails = "Trademark usage post-termination";
        violationDate = block.timestamp;
        currentState = State.violated;
        emit brand_infringement();
        emit StateTransition(State.terminated, State.violated);

    }



 function transferTo(address payable _to, uint256 _amount) internal {   // Internal helper function for safe transfers
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}
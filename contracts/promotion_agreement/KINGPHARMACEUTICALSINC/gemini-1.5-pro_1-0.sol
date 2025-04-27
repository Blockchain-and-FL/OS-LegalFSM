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
    uint256 public effectivePeriod = 5 * 365 days;
    bool public isRenewed;
    uint256 public endDate;
    uint256 public renewPeriod = 12 * 30 days;
    uint256 public renewNoticePeriod = 120 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public exclusiveOptionDeadline;
    bool public licenseGranted;
    uint256 public evaluationPeriod = 30 days;
    uint256[] public PDEQuarterlyStatus;
    uint256 public lastPdeDate;
    string public violationDetails;
    uint256 public violationDate;
    bool public isTerminated;
    string public territory = "Defined Territory";
    bool public auditErrors;
    bool public transferRights;
    bool public failSupply;
    uint256 public salesRoyalty;
    uint256[2] public salePercentages;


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
    event make_payment();


    constructor(address payable _partyA, address payable _partyB) {
        partyA.name = "Depomed, Inc.";
        partyB.name = "King Pharmaceuticals, Inc.";
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
        salePercentages = [50, 50];  // Initialize with 50%, 50%
        currentState = State.draft;
    }

    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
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
        } else {
            currentState = State.expired;
            emit StateTransition(State.active, State.expired);
        }
        emit contract_renewal_check();
    }

    function pdeRecord(uint256 _PDERequirementPerSeason) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp >= lastPdeDate, "Not after last PDE date.");

        PDEQuarterlyStatus.push(_PDERequirementPerSeason);
        lastPdeDate = lastPdeDate + 90 days;
        emit pde_record();
    }

    function pdeViolationCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        //Simplified violation check (assuming 0 represents failure)
        uint256 failureCount = 0;
        uint256 start = PDEQuarterlyStatus.length >= 6 ? PDEQuarterlyStatus.length-6 : 0;
         for(uint i = start; i < PDEQuarterlyStatus.length; i++){
            if (PDEQuarterlyStatus[i]==0){
                failureCount++;
            }
         }
        if(failureCount >= 3){
         violationDate = block.timestamp;
        violationDetails = "PDE requirements failed in 3 of the last 6 quarters";
            currentState = State.violated;
            emit StateTransition(State.active, State.violated);
        }
        emit pde_violation_check();
        

    }

    function auditRecords(uint256 auditFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(auditErrors, "No audit errors reported.");

        violationDetails = "Audit discrepancies over 5%";
        violationDate = block.timestamp;
        if(auditor!=address(0)){
             safeTransfer(auditor, auditFee);
        }
       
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
        require(_failSupply == true, "Supply is not failing");

        transferRights = true;
        violationDetails = "Production rights transferred due to supply delay";
        emit transfer_production();
    }



    function postTerminationRoyalty(uint256 _salesRoyalty, uint256[2] memory _salePercentages) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");

        salePercentages = _salePercentages;
        safeTransfer(partyA.wallet, _salesRoyalty * salePercentages[0] / 100);
        safeTransfer(partyB.wallet, _salesRoyalty * salePercentages[1] / 100);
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


     function terminateContract() public {
       // Add appropriate termination conditions here. Example condition below for illustration purposes
       if(block.timestamp>endDate){
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
       }

    }


}
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;
    
    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    address public auditor;
    
    uint public executionDate;
    uint public effectivePeriod = 5 * 365 days;
    bool public isRenewed;
    uint public endDate;
    uint public renewPeriod = 12 * 30 days;
    uint public renewNoticePeriod = 120 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public exclusiveOptionDeadline;
    bool public licenseGranted;
    uint public lastPdeDate;
    string public violationDetails;
    uint public violationDate;
    bool public isTerminated;
    string public territory;
    bool public auditErrors;
    bool public transferRights;
    bool public failSupply;
    uint public salesRoyalty;
    uint[] public salePercentages;
    uint[] public PDEQuarterlyStatus;
    uint public violationCheckCount;
    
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

    modifier onlyActor(address _actor) {
        require(msg.sender == _actor, "Unauthorized party.");
        _;
    }

    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA = Party("Depomed, Inc.", _partyAWallet, false);
        partyB = Party("King Pharmaceuticals, Inc.", _partyBWallet, false);
        currentState = State.Draft;
        salePercentages = [50, 50];
    }

    function signAgreement() public {
        require(currentState == State.Draft, "Invalid state transition.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        } else {
            revert("Unauthorized party.");
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            exclusiveOptionDeadline = executionDate + 180 days;
            endDate = executionDate + effectivePeriod;
            lastPdeDate = executionDate + 90 days;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        emit sign_agreement();
    }

    function contractRenewalCheck(bool isRenewNotice) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate + renewNoticePeriod, "Renewal period expired.");
        
        if (isRenewNotice) {
            isRenewed = true;
            endDate += renewPeriod;
        } else {
            currentState = State.Terminated;
            emit StateTransition(State.Active, State.Terminated);
        }
        emit contract_renewal_check();
    }

    function pdeRecord(uint _PDERequirement) public onlyActor(partyA.wallet) {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > lastPdeDate, "PDE Record time hasn't arrived.");
        
        PDEQuarterlyStatus.push(_PDERequirement);
        lastPdeDate += 90 days;
        
        emit pde_record();
    }
    
    function pdeViolationCheck(uint[] memory _PDEQuarterlyStatus) public onlyActor(partyA.wallet) {
        require(currentState == State.Active, "Invalid state transition.");

        uint failureCount = 0;
        for (uint i = _PDEQuarterlyStatus.length; i > 0 && i > _PDEQuarterlyStatus.length - 6; i--) {
            if (_PDEQuarterlyStatus[i - 1] == 0) {
                failureCount++;
            }
        }
        
        require(failureCount >= 3, "Insufficient failure count for violation.");
        
        currentState = State.Violated;
        violationDate = block.timestamp;
        violationDetails = "PDE requirements failed in 3 of the last 6 quarters";
        
        emit StateTransition(State.Active, State.Violated);
        emit pde_violation_check();
    }

    function auditRecords(uint auditFee) public payable {
        require(currentState == State.Active, "Invalid state transition.");
        require(auditErrors, "Audit Errors condition not met.");
        
        violationDetails = "Audit discrepancies over 5%";
        violationDate = block.timestamp;
        require(auditor != address(0), "Auditor not assigned.");
        
        // Assuming the audit fee is transferred to the auditor.
        payable(auditor).transfer(auditFee);
        
        emit audit_records();
    }
    
    function grantLicense() public onlyActor(partyB.wallet) {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < exclusiveOptionDeadline, "Exclusive option deadline passed.");
        
        licenseGranted = true;
        
        emit grant_license();
    }

    function transferProduction(bool _failSupply) public onlyActor(partyB.wallet) {
        require(currentState == State.Active, "Invalid state transition.");
        require(_failSupply, "Fail supply condition not met.");
        
        transferRights = true;
        violationDetails = "Production rights transferred due to supply delay";
        
        emit transfer_production();
    }

    function postTerminationRoyalty(uint _salesRoyalty, uint[] memory _salePercentages) public onlyActor(partyA.wallet) payable {
        require(currentState == State.Terminated, "Invalid state transition.");
        
        salePercentages = _salePercentages;
        uint partyARoyalty = (_salesRoyalty * salePercentages[0]) / 100;
        uint partyBRoyalty = (_salesRoyalty * salePercentages[1]) / 100;
        
        partyA.wallet.transfer(partyARoyalty);
        partyB.wallet.transfer(partyBRoyalty);
        
        emit post_termination_royalty();
    }

    function brandInfringement(bool brandInfringementStatus) public {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(brandInfringementStatus, "Brand infringement condition not met.");
        
        violationDetails = "Trademark usage post-termination";
        violationDate = block.timestamp;
        
        currentState = State.Violated;
        emit StateTransition(State.Terminated, State.Violated);
        emit brand_infringement();
    }
}
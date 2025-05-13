// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Terminated, Violated, Expired }
    State public currentState;
    
    address public partyAWallet;
    address public partyBWallet;
    address public auditor;
    
    bool public partyASigned = false;
    bool public partyBSigned = false;
    bool public isRenewed = false;
    bool public licenseGranted = false;
    bool public auditErrors = false;
    bool public transferRights = false;
    bool public failSupply = false;
    bool public isTerminated = false;
    
    uint public executionDate;
    uint public effectivePeriod = 5 * 365 days;
    uint public endDate;
    uint public exclusiveOptionDeadline;
    uint public renewPeriod = 12 * 30 days;
    uint public renewNoticePeriod = 120 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public evaluationPeriod = 30 days;
    uint public lastPdeDate;
    uint public violationDate;
    uint public salesRoyalty;
    uint[] public salePercentages = [50, 50];
    
    string public territory = "Defined Territory";
    string public violationDetails;
    string[] public PDEQuarterlyStatus;
    
    event StateTransition(State from, State to);
    event SignAgreement();
    event ContractRenewalCheck();
    event PdeRecord();
    event PdeViolationCheck();
    event AuditRecords();
    event GrantLicense();
    event TransferProduction();
    event PostTerminationRoyalty();
    event BrandInfringement();

    constructor(address _partyAWallet, address _partyBWallet) {
        partyAWallet = _partyAWallet;
        partyBWallet = _partyBWallet;
        currentState = State.Draft;
    }

    modifier onlyPartyA() {
        require(msg.sender == partyAWallet, "Unauthorized: Not Party A");
        _;
    }
    
    modifier onlyPartyB() {
        require(msg.sender == partyBWallet, "Unauthorized: Not Party B");
        _;
    }
    
    modifier onlyParties() {
        require(msg.sender == partyAWallet || msg.sender == partyBWallet, "Unauthorized: Not a Party");
        _;
    }

    function signAgreement() public onlyParties {
        require(currentState == State.Draft, "Invalid state transition.");
        
        if (msg.sender == partyAWallet) {
            partyASigned = true;
        }
        
        if (msg.sender == partyBWallet) {
            partyBSigned = true;
        }
        
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            exclusiveOptionDeadline = executionDate + 180 days;
            endDate = executionDate + effectivePeriod;
            lastPdeDate = executionDate + 90 days;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
        
        emit SignAgreement();
    }

    function contractRenewalCheck(bool isRenewNotice) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp <= endDate + renewNoticePeriod, "Renewal period passed.");
        
        if (isRenewNotice) {
            isRenewed = true;
            endDate += renewPeriod;
        } else {
            currentState = State.Expired;
            emit StateTransition(State.Active, State.Expired);
        }
        
        emit ContractRenewalCheck();
    }

    function pdeRecord(string memory _PDERequirementPerSeason) public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > lastPdeDate, "Not time for PDE recording yet.");
        
        PDEQuarterlyStatus.push(_PDERequirementPerSeason);
        lastPdeDate += 90 days;
        
        emit PdeRecord();
    }
    
    function pdeViolationCheck() public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        
        uint failures = 0;
        uint start = PDEQuarterlyStatus.length >= 6 ? PDEQuarterlyStatus.length - 6 : 0;
        
        for (uint i = start; i < PDEQuarterlyStatus.length; i++) {
            if (keccak256(abi.encodePacked(PDEQuarterlyStatus[i])) == keccak256(abi.encodePacked("failure"))) {
                failures++;
            }
        }
        
        require(failures >= 3, "PDE requirements not met for 3 of the last 6 quarters.");
        
        violationDate = block.timestamp;
        violationDetails = "PDE requirements failed in 3 of the last 6 quarters";
        currentState = State.Violated;
        
        emit PdeViolationCheck();
        emit StateTransition(State.Active, State.Violated);
    }

    function auditRecords(uint auditFee) public onlyParties payable {
        require(currentState == State.Active, "Invalid state transition.");
        require(auditErrors, "No audit errors to address.");
        
        violationDetails = "Audit discrepancies over 5%";
        violationDate = block.timestamp;
        if (auditor != address(0)) payable(auditor).transfer(auditFee);
        
        emit AuditRecords();
    }

    function grantLicense() public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < exclusiveOptionDeadline, "Exclusive option deadline passed.");
        
        licenseGranted = true;
        
        emit GrantLicense();
    }

    function transferProduction(bool _failSupply) public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(_failSupply, "Supply failure criteria not met.");
        
        transferRights = true;
        violationDetails = "Production rights transferred due to supply delay";
        
        emit TransferProduction();
    }

    function postTerminationRoyalty(uint _salesRoyalty, uint[] memory _salePercentages) public onlyPartyA payable {
        require(currentState == State.Terminated, "Invalid state transition.");
        
        salePercentages = _salePercentages;
        
        uint paymentToPartyA = _salesRoyalty * salePercentages[0] / 100;
        uint paymentToPartyB = _salesRoyalty * salePercentages[1] / 100;
        
        payable(partyAWallet).transfer(paymentToPartyA);
        payable(partyBWallet).transfer(paymentToPartyB);
        
        emit PostTerminationRoyalty();
    }

    function brandInfringement(bool brandInfringement) public onlyParties {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(brandInfringement, "No brand infringement occurred.");
        
        violationDetails = "Trademark usage post-termination";
        violationDate = block.timestamp;
        currentState = State.Violated;
        
        emit BrandInfringement();
        emit StateTransition(State.Terminated, State.Violated);
    }
}

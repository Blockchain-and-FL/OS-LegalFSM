pragma solidity ^0.8.0;

contract Agreement {

    struct Party {
        string name;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    address public auditParty;

    uint public signDate;
    uint public executionDate;
    uint public effectivePeriod;
    bool public isRenewed;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    bool public isTerminated;
    bool public sourceCodeHosted;
    bool public licenseStatus;
    bool public softwareModificationStatus;
    uint public annualFee;
    string public IPRights;
    string public developmentOwnership;
    bool[2] public developmentSupport; // ["continuousByA", "independentByB"]
    uint public auditThreshold;
    bool public softwareInstalled;
    string public violationDetails;
    uint public violationDate;
    bool public remoteAccess;
    uint public auditResult;
    bool public transferStatus;


    mapping(address => bool) public customers;


    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    event AgreementSigned();
    event SoftwareInstalled();
    event AccessGranted(address customer);
    event UnauthorizedAccess();
    event SourceCodeHosted();
    event EscrowTriggered();
    event SourceCodeUsed();
    event UnauthorizedSourceCodeUse();
    event AnnualFeePaid();
    event IPOwnershipTransferred();
    event ContractRenewed();
    event ContractTransferred();
    event AuditCompleted();
    event AuditFailed();
    event TerminationNotified();
    event AgreementTerminated();
    event IPViolation();


    constructor() {
        partyA.name = "Commerce One";
        partyB.name = "Corio";
        executionDate = 1002771200; //"1999-10-29"  Assuming Unix timestamp
        effectivePeriod = 5 * 365 days;
        renewPeriod = 365 days;
        terminationNoticePeriod = 30 days;
        annualFee = 100000;
        IPRights = partyA.name;
        developmentOwnership = partyB.name;
        developmentSupport[1] = true;  // independentByB is true initially
        auditThreshold = 5; // Representing 5%
        currentState = State.Draft;

   }



   // Helper functions for checks

     function isWithinEffectivePeriod() internal view returns (bool) {
        uint endDate = executionDate + effectivePeriod;
         if(isRenewed){
            endDate += renewPeriod;
         }

         return block.timestamp <= endDate;
    }

    modifier onlyParty() {
        require(msg.sender == address(this) || msg.sender == tx.origin , "Only parties can call this function.");
        _;
    }


    // Transitions

    function sign_agreement() external onlyParty {
        require(currentState == State.Draft, "Agreement is not in draft state.");
        if (msg.sender == tx.origin && keccak256(bytes(partyA.name)) == keccak256(bytes(msg.sender))) {
            partyA.signed = true;
        } else if (msg.sender == tx.origin && keccak256(bytes(partyB.name)) == keccak256(bytes(msg.sender))) {
           partyB.signed=true;
        } 

        if(partyA.signed && partyB.signed && isWithinEffectivePeriod()){
                signDate = block.timestamp;
                licenseStatus = true;
                softwareModificationStatus = true;
                currentState = State.Active; // Transition to Active state
                emit AgreementSigned();
             }

    }

    function install_software() external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(msg.sender == tx.origin && keccak256(bytes(partyB.name)) == keccak256(bytes(msg.sender)), "Only partyB can install.");
        require(licenseStatus == true, "License not active.");
        softwareInstalled = true;
        emit SoftwareInstalled();
    }

    function grant_access(address customer) external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(msg.sender == tx.origin && keccak256(bytes(partyB.name)) == keccak256(bytes(msg.sender)), "Only partyB can grant access.");


        if(licenseStatus == true && remoteAccess == true){
          customers[customer] = true;

          emit AccessGranted(customer);
        }
        else{
           revert("Unauthorized access attempt!");
        }
    }


    function source_code_hosting() external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(msg.sender == tx.origin && keccak256(bytes(partyA.name)) == keccak256(bytes(msg.sender)), "Only PartyA can host code.");
        require(block.timestamp > executionDate + 60 days, "Cannot host source code before 60 days.");
        require(sourceCodeHosted == false, "Source code already hosted.");
        sourceCodeHosted = true;
        emit SourceCodeHosted();
    }

    function escrow_trigger(bool partyAStatus, string memory breachSeverity, bool secretAgreement, bool codeAccess ) external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(msg.sender == tx.origin && keccak256(bytes(partyA.name)) == keccak256(bytes(msg.sender)), "Only partyA can trigger escrow.");

        require(partyAStatus == true, "Party A not bankrupt."); // Assuming true represents "bankrupt"
        require(keccak256(bytes(breachSeverity)) == keccak256(bytes("severe")), "Breach not severe.");

        codeAccess = true;
        secretAgreement = true;
         emit EscrowTriggered();
    }

    function use_source_code(string memory usageType) external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(msg.sender == tx.origin && keccak256(bytes(partyB.name)) == keccak256(bytes(msg.sender)), "Only Party B can use source code.");
        
        require(currentState == State.Active, "Agreement not active.");
        if( keccak256(bytes(usageType)) == keccak256(bytes("maintenance")) || keccak256(bytes(usageType)) == keccak256(bytes("support")) ){
        emit SourceCodeUsed();

        } else {
            revert("Unauthorized use of source code!");
        }
    }


    function pay_annual_fee(uint amount) payable external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(msg.sender == tx.origin && keccak256(bytes(partyB.name)) == keccak256(bytes(msg.sender)), "Only partyB can pay.");
        require(amount > 0, "Fee must be greater than zero.");
        require(msg.value == amount, "Incorrect amount sent.");

        payable(address(this)).transfer(msg.value); // Transfer to the contract, representing partyA
        emit AnnualFeePaid();
    }


    function ip_ownership_transfer() external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");

        if (developmentSupport[0] == true) { // continuousByA is true
            IPRights = partyA.name;
        }
        if (developmentSupport[1] == true) {  // independentByB is true
            developmentOwnership = partyB.name;
        }

        emit IPOwnershipTransferred();

    }

    function contract_renewal_check() external onlyParty {
          require(currentState == State.Active, "Agreement is not active.");
        uint endDate = executionDate + effectivePeriod;

        require(block.timestamp >= endDate && isTerminated == false, "Contract cannot be renewed yet.");
     
        isRenewed = true;
        effectivePeriod += renewPeriod; // Extend the effectivePeriod
         emit ContractRenewed();
    }



    function transfer_contract(bool controlChange, bool isCompetitor, bool isCompetitorApproval, address transferParty) external onlyParty {
          require(currentState == State.Active, "Agreement is not active.");
        require(controlChange == true, "Control change not indicated.");

        if(!isCompetitor || (isCompetitor && isCompetitorApproval)){

            transferStatus = true;

            emit ContractTransferred();

        }else {
             revert("Cannot transfer to a competitor without written consent.");

        }
    }

    function audit_check(bool auditStatus, address _auditParty, uint _auditResult, uint auditFee) payable external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        uint endDate = executionDate + effectivePeriod;
        if(isRenewed){
           endDate += renewPeriod;

        }
        require(block.timestamp > endDate + (3 * 365 days) && auditParty != address(0), "Audit conditions not met.");

        auditParty = _auditParty; // Update auditParty's address

        if (auditStatus == true) { // Assuming true means audit completed
            if (_auditResult * 100>= auditThreshold) { // Simulate percentage comparison with auditThreshold * 100
                payable(auditParty).transfer(msg.value);
                 emit AuditCompleted();

            } 
        } else {
               revert("Audit not yet completed.");
            }
    }




    function notify_termination() external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
         uint endDate = executionDate + effectivePeriod;
         if(isRenewed){
            endDate += renewPeriod;

         }
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late to notify termination.");
        terminationNoticeDate = block.timestamp;
        emit TerminationNotified();
    }


    function terminate_agreement() external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
         uint endDate = executionDate + effectivePeriod;
               if(isRenewed){
                  endDate += renewPeriod;
               }
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Cannot terminate yet.");


        terminationDate = block.timestamp;
        isTerminated = true;
        remoteAccess = false;
        currentState = State.Terminated; // Transition to Terminated state
          emit AgreementTerminated();

    }

    function use_intellectual_property(bool IPUsageCheck) external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");


        require(IPUsageCheck == false, "IP usage is within contract scope.");

        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        currentState = State.Violated; // Transition to Violated state
         emit IPViolation();

    }



}
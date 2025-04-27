pragma solidity ^0.8.0;

enum State { draft, active, terminated, violated, completed }

contract ContractAgreement {

    address payable public partyA;
    address payable public partyB;
    address public auditParty;

    string public partyAName;
    string public partyBName;

    bool public partyASigned;
    bool public partyBSigned;

    uint256 public signDate;
    uint256 public executionDate;
    uint256 public effectivePeriod;
    bool public isRenewed;
    uint256 public renewPeriod;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated;
    bool public sourceCodeHosted;
    bool public licenseStatus;
    bool public softwareModificationStatus;
    uint256 public annualFee;
    string public IPRights;
    string public developmentOwnership;
    bool[2] public developmentSupport; // [continuousByA, independentByB]
    uint256 public auditThreshold; 
    bool public softwareInstalled;
    string public violationDetails;
    uint256 public violationDate;
    bool public remoteAccess;
    uint256 public auditResult;
    bool public transferStatus;


    mapping(address => bool) public customers;

    State public currentState;


    event StateTransition(State from, State to);
    event sign_agreement();
    event install_software();
    event grant_access();
    event source_code_hosting();
    event escrow_trigger();
    event use_source_code();
    event pay_annual_fee();
    event ip_ownership_transfer();
    event contract_renewal_check();
    event transfer_contract();
    event audit_check();
    event notify_termination();
    event terminate_agreement();
    event use_intellectual_property();
    event make_payment();


    constructor(address _partyA, address _partyB) {
        partyAName = "Commerce One";
        partyBName = "Corio";
        partyASigned = false;
        partyBSigned = false;
        auditParty = address(0);
        signDate = 0;
        executionDate = 19991029; // YYYYMMDD format for simplicity within the contract
        effectivePeriod = 5 * 365 days;
        isRenewed = false;
        renewPeriod = 365 days;
        terminationNoticePeriod = 30 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        isTerminated = false;
        sourceCodeHosted = false;
        licenseStatus = false;
        softwareModificationStatus = false;
        annualFee = 100000;
        IPRights = partyAName;
        developmentOwnership = partyBName;
        developmentSupport = [false, true];
        auditThreshold = 5; // Representing 5%
        softwareInstalled = false;
        violationDetails = "";
        violationDate = 0;
        remoteAccess = false;
        auditResult = 0;
        transferStatus = false;
        partyA = payable(_partyA);
        partyB = payable(_partyB);
        currentState = State.draft;
    }


    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }



    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");

        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }


        if (partyASigned && partyBSigned && block.timestamp <= executionDate + effectivePeriod) {
            signDate = block.timestamp;
            licenseStatus = true;
            softwareModificationStatus = true;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();

    }


    function installSoftware() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(licenseStatus == true, "License status is not true");

        softwareInstalled = true;
         emit install_software();
    }


    function grantAccess(address customer, bool remoteAccessStatus) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");


        if(licenseStatus == true && remoteAccessStatus == true) {
            customers[customer] = true;
             emit grant_access();
        } else {
            revert("Unauthorized access attempt!");
        }
        
    }



    function sourceCodeHosting() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp >= executionDate + 60 days && !sourceCodeHosted, "Condition not met.");

        sourceCodeHosted = true;
        emit source_code_hosting();
    }



 function escrowTrigger(bool partyAStatusIsBankrupt, bool breachIsSevere, bool secretAgreementStatus, bool codeAccessStatus) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(partyAStatusIsBankrupt && breachIsSevere, "Conditions not met.");

        codeAccessStatus = true;  // Directly update the input variable
        secretAgreementStatus = true;
         emit escrow_trigger();
    }


    function useSourceCode(bool secretAgreementCheck, string memory usageType) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(secretAgreementCheck == true, "Secret agreement is not true.");


        if(keccak256(abi.encodePacked(usageType)) == keccak256(abi.encodePacked("maintenance")) || keccak256(abi.encodePacked(usageType)) == keccak256(abi.encodePacked("support"))) {

             emit use_source_code();

        } else{

            revert("Unauthorized use of source code!");
        }

    }


    function payAnnualFee(uint256 amount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(amount > 0 , "Annual fee must be greater than Zero");
        safeTransfer(partyA, amount);
         emit pay_annual_fee();

    }


     function ipOwnershipTransfer() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");

        if (developmentSupport[0] == true) { // continuousByA
            IPRights = partyAName;
        }


        if(developmentSupport[1] == true) { // independentByB
            developmentOwnership = partyBName;
        }

         emit ip_ownership_transfer();
    }



//  Helper function to calculate end date based on renewals
    function getEndDate() internal view returns (uint256 endDate) {
        endDate = executionDate + effectivePeriod;
        if (isRenewed) {
            endDate += renewPeriod; 
        }
    }

    function contractRenewalCheck() public {
        uint256 endDate = getEndDate();
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated, "Conditions not met");


        isRenewed = true;

        // Update endDate based on the new renewal status
        endDate = getEndDate();  // Recalculate endDate


         emit contract_renewal_check();
    }

    function transferContract(bool controlChange, bool isCompetitor, bool isCompetitorApproval, address transferPartyAddress) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(controlChange == true, "Control Change is false.");

        if(!isCompetitor || (isCompetitor && isCompetitorApproval)) {

            transferStatus= true;

            if(msg.sender == partyA) {
                partyA = payable(transferPartyAddress);
            }
            else {
                partyB = payable(transferPartyAddress);
            }

             emit transfer_contract();

        } else {
            revert("Cannot transfer to a competitor without written consent.");
        }
    }



     function auditCheck(string memory auditStatus, address _auditParty,  uint256 auditResult, uint256 auditFee) public {
        uint256 endDate = getEndDate(); // Calculate endDate considering renewals
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate + 3 years && auditParty != address(0), "Conditions not met");

        auditParty = _auditParty;

          if(keccak256(abi.encodePacked(auditStatus)) == keccak256(abi.encodePacked("completed"))) {

            if (auditResult > auditThreshold) {
             safeTransfer(payable(auditParty), auditFee);
           }
            emit audit_check();

        } else {
            revert("Audit not yet completed.");
        }
    }





 function notifyTermination() public {
        uint256 endDate = getEndDate(); // Calculate end date considering renewals


        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Condition not met");


        terminationNoticeDate = block.timestamp;

         emit notify_termination();
    }


    function terminateAgreement() public {
        uint256 endDate = getEndDate();
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Conditions not met.");


        terminationDate = block.timestamp;
        isTerminated = true;
        remoteAccess = false;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }


    function useIntellectualProperty(bool IPUsageCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!IPUsageCheck, "IP Usage Check is true");

        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        currentState = State.violated;
        emit use_intellectual_property();
        emit StateTransition(State.active, State.violated);

    }


        function makePayment(bool checkResult, uint arrivalDate, uint amount) public {
        require(currentState == State.arrived, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(checkResult, "Check result is false.");
        require(block.timestamp <= arrivalDate + 2 days, "Payment time passed.");

        // paymentDate = block.timestamp;  paymentDate is not defined in the given context.
        safeTransfer(partyB, amount);
        currentState = State.completed;

        emit make_payment();
        emit StateTransition(State.arrived, State.completed);


}


}
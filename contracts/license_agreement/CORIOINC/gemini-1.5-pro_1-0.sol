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
    uint256 public auditThreshold; // Represented as a whole number, e.g., 5 for 5%
    bool public softwareInstalled;
    string public violationDetails;
    uint256 public violationDate;
    bool public remoteAccess;
    uint256 public auditResult;  // Represented as a whole number.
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



    constructor(address payable _partyA, address payable _partyB) {
        partyAName = "Commerce One";
        partyBName = "Corio";
        partyA = _partyA;
        partyB = _partyB;
        partyASigned = false;
        partyBSigned = false;
        auditParty = address(0);
        signDate = 0;
        executionDate = 1038585600; //"1999-10-29"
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
        auditThreshold = 5; // 5%
        softwareInstalled = false;
        violationDetails = "";
        violationDate = 0;
        remoteAccess = false;
        auditResult = 0;
        transferStatus = false;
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
        require(licenseStatus == true, "License status is false.");
        softwareInstalled = true;
        emit install_software();
    }


    function grantAccess(address customer, bool _remoteAccess) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
         if (licenseStatus && _remoteAccess) {
            customers[customer] = true;
             emit grant_access();

        } else {
            revert("Unauthorized access attempt!");

         }
    }

    function sourceCodeHosting() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp >= executionDate + 60 days, "Time condition not met.");
        require(sourceCodeHosted == false, "Source code already hosted");

        sourceCodeHosted = true;
        emit source_code_hosting();

    }


    function escrowTrigger(bool partyAStatusIsBankrupt, bool breachIsSevere, bool codeAccess, bool secretAgreement) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(partyAStatusIsBankrupt, "Party A status not bankrupt.");
        require(breachIsSevere, "Breach not severe.");

        codeAccess = true;
        secretAgreement = true;
        emit escrow_trigger();

    }


    function useSourceCode(bool accessGranted, string memory usageType) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(accessGranted == true, "Secret agreement is false.");

        if (keccak256(bytes(usageType)) == keccak256(bytes("maintenance")) || keccak256(bytes(usageType)) == keccak256(bytes("support"))) {
            emit use_source_code();
        } else {
            revert("Unauthorized use of source code!");
        }
    }




    function payAnnualFee(uint256 _annualFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(_annualFee > 0, "Annual fee must be greater than 0.");


        safeTransfer(partyA, _annualFee);
        // Record payment (implementation specific to chosen storage method)


        emit pay_annual_fee();
    }



    function ipOwnershipTransfer(bool continuousSupportByA, bool independentDevelopmentByB) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");

        if (continuousSupportByA) {
            IPRights = partyAName;
        }

        if (independentDevelopmentByB) {
            developmentOwnership = partyBName;
        }
        emit ip_ownership_transfer();
    }



    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");

        uint256 endDate = executionDate + effectivePeriod;
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met.");


        isRenewed = true;
        effectivePeriod += renewPeriod;  // Extend effective period

        emit contract_renewal_check();
    }



    function transferContract(bool controlChange, bool isCompetitor, bool isCompetitorApproval, address _transferParty) public {

        require(currentState == State.active, "Invalid state transition.");

        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");


        require(controlChange, "Control change not requested.");



        if (!isCompetitor || (isCompetitor && isCompetitorApproval)) {
            transferStatus = true;



            if(msg.sender == partyA) { partyA = payable(_transferParty);}
            else if(msg.sender == partyB) { partyB = payable(_transferParty);}
             emit transfer_contract();


        } else {

            revert("Cannot transfer to a competitor without written consent.");
        }
    }





    function auditCheck(bool auditStatusIsCompleted, address _auditParty, uint256 _auditResult, uint256 auditFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        uint256 endDate = executionDate + effectivePeriod;

        require(block.timestamp > endDate + 3 years && _auditParty != address(0), "Audit conditions not met.");



        auditParty = _auditParty;

        if (auditStatusIsCompleted) {

            if (_auditResult > auditThreshold) {
                safeTransfer(payable(auditParty), auditFee);
            }
             emit audit_check();

        }
         else {
            revert("Audit not yet completed.");


        }
    }



    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        uint256 endDate = executionDate + effectivePeriod;


        require(block.timestamp < endDate - terminationNoticePeriod, "Too late to provide termination notice.");


        terminationNoticeDate = block.timestamp;
        emit notify_termination();

    }


    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");

        uint256 endDate = executionDate + effectivePeriod;
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Termination conditions not met.");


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


        require(!IPUsageCheck, "IP usage is within contract scope.");


        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        currentState = State.violated;
        emit use_intellectual_property();
        emit StateTransition(State.active, State.violated);

    }




}
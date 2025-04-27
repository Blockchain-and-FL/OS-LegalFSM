pragma solidity ^0.8.0;

enum State { draft, active, terminated, violated }

contract ContractAgreement {

    address payable public partyA;
    address payable public partyB;
    address payable public auditParty;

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
    uint256 public auditThreshold; // Consider using a basis point representation for percentages
    bool public softwareInstalled;
    string public violationDetails;
    uint256 public violationDate;
    bool public remoteAccess;
    uint256 public auditResult; // Consider using a basis point representation for percentages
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
        partyA = _partyA;
        partyAName = "Commerce One";
        partyB = _partyB;
        partyBName = "Corio";
        executionDate = 1038585600; //"1999-10-29"
        effectivePeriod = 5 * 365 days;
        renewPeriod = 365 days;
        terminationNoticePeriod = 30 days;
        annualFee = 100000;
        IPRights = partyAName;
        developmentOwnership = partyBName;
        developmentSupport = [false, true];
        auditThreshold = 5; //  Representing 5%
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
        require(licenseStatus, "License status is false.");
        softwareInstalled = true;
        emit install_software();
    }


    function grantAccess(address _customer, bool _remoteAccess) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        if(licenseStatus && _remoteAccess){
            customers[_customer] = true;
        }
        else{
            revert("Unauthorized access attempt!");
        }
        emit grant_access();
    }

    function sourceCodeHosting() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp >= executionDate + 60 days, "Time condition not met.");
        require(!sourceCodeHosted, "Source code already hosted.");
        sourceCodeHosted = true;
        emit source_code_hosting();
    }

    function escrowTrigger(bool _partyAStatus, string memory _breachSeverity, bool _secretAgreement, bool _codeAccess) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(_partyAStatus , "Party A not bankrupt"); // Assuming _partyAStatus represents bankruptcy status
        require(keccak256(abi.encodePacked(_breachSeverity)) == keccak256(abi.encodePacked("severe")), "Breach not severe.");
        _codeAccess = true;
        _secretAgreement = true;
        emit escrow_trigger();
    }


    function useSourceCode(bool _secretAgreement, string memory _usageType) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(_secretAgreement, "Secret agreement is false.");

        if (
            keccak256(abi.encodePacked(_usageType)) == keccak256(abi.encodePacked("maintenance")) ||
            keccak256(abi.encodePacked(_usageType)) == keccak256(abi.encodePacked("support"))
        ) {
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
        // Record payment transaction (implementation omitted as no specific method was provided)
        emit pay_annual_fee();
    }

    function ipOwnershipTransfer(bool _developmentSupportContinuousByA, bool _developmentSupportIndependentByB) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");

        if (_developmentSupportContinuousByA) {
            IPRights = partyAName;
        }

        if (_developmentSupportIndependentByB) {
            developmentOwnership = partyBName;
        }
        emit ip_ownership_transfer();
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= executionDate + effectivePeriod && !isTerminated, "Renewal conditions not met.");
        isRenewed = true;
        effectivePeriod += renewPeriod;
        emit contract_renewal_check();
    }

    function transferContract(bool _controlChange, bool _isCompetitor, bool _isCompetitorApproval, address payable _transferParty) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(_controlChange, "Control change not initiated.");


        if (!_isCompetitor || (_isCompetitor && _isCompetitorApproval)) {
            transferStatus = true;
            if (msg.sender == partyA) {
                partyA = _transferParty;
            } else {
                partyB = _transferParty;
            }
        } else {
            revert("Cannot transfer to a competitor without written consent.");
        }

        emit transfer_contract();
    }

    function auditCheck(bool _auditStatus, address payable _auditPartyAddress, uint256 _auditResultValue, uint256 _auditFee) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > executionDate + effectivePeriod + 3 * 365 days && auditParty != address(0), "Audit conditions not met.");

        auditParty = _auditPartyAddress;

        if (_auditStatus) {
            if (_auditResultValue > auditThreshold) {
                safeTransfer(auditParty, _auditFee);
            }
        } else {
            revert("Audit not yet completed.");
        }
        emit audit_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp <= executionDate + effectivePeriod - terminationNoticePeriod, "Too late to notify termination.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }


    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= executionDate + effectivePeriod && terminationNoticeDate != 0, "Termination conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        remoteAccess = false;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function useIntellectualProperty(bool _IPUsageCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(!_IPUsageCheck, "IP usage is within contract scope.");

        violationDate = block.timestamp;
        violationDetails = "IP usage is out of contract scope.";
        currentState = State.violated;
        emit use_intellectual_property();
        emit StateTransition(State.active, State.violated);

    }


}
pragma solidity ^0.8.0;

contract LicensingAgreement {

    struct Party {
        string name;
        bool signed;
    }

    Party public partyA;
    Party public partyB;
    address public auditor;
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


    enum State { Draft, Active, Terminated, Violated, Expired }
    State public currentState;

    constructor() {
        partyA.name = "Depomed, Inc.";
        partyB.name = "King Pharmaceuticals, Inc.";
        salePercentages = [50, 50];
        currentState = State.Draft;
    }

    modifier onlyParty() {
        require(msg.sender == address(this) || (msg.sender == tx.origin && (partyA.name == msg.sender || partyA.name == msg.sender )), "Only parties can call this function.");
        _;


    }
    event StateTransition(State from, State to);
    

    function signAgreement() external onlyParty {
        require(currentState == State.Draft, "Not in Draft state");

        if (msg.sender == tx.origin && partyA.name == msg.sender)  {
            partyA.signed = true;
        } else if (msg.sender == tx.origin && partyB.name == msg.sender) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            exclusiveOptionDeadline = executionDate + 180 days;
            endDate = executionDate + effectivePeriod;
            lastPdeDate = executionDate + 90 days;
            emit StateTransition(State.Draft, State.Active);

            currentState = State.Active;
        }
    }

    function contractRenewalCheck(bool _isRenewNotice) external onlyParty{
        require(currentState == State.Active, "Not in Active state");
        require(block.timestamp >= endDate - renewNoticePeriod && block.timestamp <= endDate , "Not within renewal notice period");

        if (_isRenewNotice) {
            isRenewed = true;
            endDate = endDate + renewPeriod;
        } else {
            emit StateTransition(State.Active, State.Expired);
            currentState = State.Expired;
        }
    }

    function pdeRecord(uint256 _PDERequirementPerSeason) external onlyParty {
        require(currentState == State.Active, "Not in Active state");
        require(msg.sender == tx.origin && partyA.name == msg.sender, "Only partyA can call this function.");
        require(block.timestamp >= lastPdeDate, "Not after last PDE date");


        PDEQuarterlyStatus.push(_PDERequirementPerSeason);
        lastPdeDate = lastPdeDate + 90 days;
    }

    function pdeViolationCheck() external onlyParty {
        require(currentState == State.Active, "Not in Active state");
        require(msg.sender == tx.origin && partyA.name == msg.sender, "Only partyA can call this function.");
        require(PDEQuarterlyStatus.length >= 6 && (PDEQuarterlyStatus[PDEQuarterlyStatus.length - 1] == 0 || PDEQuarterlyStatus[PDEQuarterlyStatus.length-2] ==0 || PDEQuarterlyStatus[PDEQuarterlyStatus.length -3] == 0 || PDEQuarterlyStatus[PDEQuarterlyStatus.length -4] == 0 || PDEQuarterlyStatus[PDEQuarterlyStatus.length - 5] == 0 || PDEQuarterlyStatus[PDEQuarterlyStatus.length-6] == 0 )  , "PDE requirements not failed in 3 of last 6 quarters");

        violationDate = block.timestamp;
        violationDetails = "PDE requirements failed in 3 of the last 6 quarters";
        emit StateTransition(State.Active, State.Violated);
        currentState = State.Violated;
    }

    function auditRecords(uint256 _auditFee) external onlyParty payable {
        require(currentState == State.Active, "Not in Active state");


        require(auditErrors, "No audit errors");

        violationDetails = "Audit discrepancies over 5%";
        violationDate = block.timestamp;
                payable(auditor).transfer(_auditFee);

    }

    function grantLicense() external onlyParty{
        require(currentState == State.Active, "Not in Active state");
        require(msg.sender == tx.origin && partyB.name == msg.sender, "Only partyB can call this.");

        require(block.timestamp < exclusiveOptionDeadline, "Exclusive option deadline passed");

        licenseGranted = true;
    }

    function transferProduction(bool _failSupply) external onlyParty{
        require(currentState == State.Active, "Not in Active state");
        require(msg.sender == tx.origin && partyB.name == msg.sender, "Only partyB can call this");


        require(_failSupply, "Supply not failed");

        transferRights = true;
        violationDetails = "Production rights transferred due to supply delay";
    }





    function postTerminationRoyalty(uint256 _salesRoyalty, uint256[2] memory _salePercentages) external onlyParty{
        require(currentState == State.Terminated, "Not in Terminated state");
        require(msg.sender == tx.origin && partyA.name == msg.sender, "Only partyA can call this function.");


        salePercentages = _salePercentages;

        payable(address(uint160(bytes20(partyA.name)))).transfer(_salesRoyalty * salePercentages[0] / 100);
       payable(address(uint160(bytes20(partyB.name)))).transfer(_salesRoyalty * salePercentages[1] / 100);



    }

    function brandInfringement(bool _brandInfringement) external onlyParty{
        require(currentState == State.Terminated, "Not in Terminated state");


        require(_brandInfringement, "No brand infringement");

        violationDetails = "Trademark usage post-termination";
        violationDate = block.timestamp;
        emit StateTransition(State.Terminated, State.Violated);
        currentState = State.Violated;

    }


    function terminate() external onlyParty {
        emit StateTransition(currentState, State.Terminated);
        currentState = State.Terminated;

    }





}
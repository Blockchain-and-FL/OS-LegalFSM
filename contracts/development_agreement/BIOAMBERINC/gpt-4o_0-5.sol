// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Expired, Violated, Terminated }
    State public currentState;

    struct Party {
        string name;
        bool signed;
        string license;
        bool consent;
        address payable wallet;
    }

    Party public partyA = Party("Bioamber", false, "", false, payable(msg.sender)); // Assuming msg.sender is partyA
    Party public partyB = Party("Cargill", false, "", false, payable(address(0))); // Placeholder for partyB's address

    uint256 public executionDate;
    uint256 public effectivePeriod = 4 * 365 days;
    uint256 public endDate;
    bool public isTerminated = false;
    uint256 public terminationDate;
    bool public isRenewed = false;
    uint256 public renewPeriod = 12 * 30 days;
    string public governingLaw = "Minnesota, USA";
    string public violationDetails;
    uint256 public violationDate;
    string public biocatalyst;
    uint256 public nextAuditDate;
    bool public milestone3Achieved = false;
    string public auditStatus = "inactive";
    bool public milestone3PaymentStatus;
    bool public partyBResearchGranted;
    bool public partyBCommercialLicense;

    event StateTransition(State from, State to);
    event SignAgreement();
    event ContractRenewalCheck();
    event EvaluateBiocatalysts();
    event GrantLicenseForB();
    event GrantLicenseForA();
    event GrantAssignment();
    event AttemptAssignment();
    event MilestonePayment();
    event GrantResearchLicense();
    event GrantCommercialLicense();
    event AuditRight();

    modifier onlyPartyA() {
        require(msg.sender == partyA.wallet, "Unauthorized: Not Party A");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB.wallet, "Unauthorized: Not Party B");
        _;
    }

    modifier eitherParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized: Neither Party");
        _;
    }

    constructor(address payable _partyBWallet) {
        partyB.wallet = _partyBWallet;
        currentState = State.Draft;
    }

    function signAgreement() public eitherParty {
        require(currentState == State.Draft, "Invalid state transition.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextAuditDate = executionDate + 365 days;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }

        emit SignAgreement();
    }

    function contractRenewalCheck(bool renewDecision) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < endDate, "Contract already ended.");
        require(!isTerminated, "Contract is terminated.");

        if (renewDecision) {
            isRenewed = true;
            endDate += renewPeriod;
        } else {
            currentState = State.Expired;
            terminationDate = block.timestamp;
            isTerminated = true;
            emit StateTransition(State.Active, State.Expired);
        }

        emit ContractRenewalCheck();
    }

    function evaluateBiocatalysts(string memory _biocatalyst) public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        require(keccak256(abi.encodePacked(_biocatalyst)) != keccak256(abi.encodePacked("E. coli")), "Invalid biocatalyst.");

        biocatalyst = _biocatalyst;
        violationDetails = "Attempted development of non-E. coli biocatalyst";
        violationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Violated;
        emit StateTransition(State.Active, State.Violated);
        emit EvaluateBiocatalysts();
    }

    function grantLicenseForB() public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        partyB.license = "exclusive, worldwide, royalty-free";
        emit GrantLicenseForB();
    }

    function grantLicenseForA() public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        partyA.license = "exclusive, royalty-free";
        emit GrantLicenseForA();
    }

    function grantAssignment() public eitherParty {
        require(currentState == State.Active, "Invalid state transition.");
        
        if (msg.sender == partyA.wallet) {
            partyB.consent = true;
        } else {
            partyA.consent = true;
        }

        emit GrantAssignment();
    }

    function attemptAssignment() public eitherParty {
        require(currentState == State.Active, "Invalid state transition.");

        if (msg.sender == partyA.wallet) {
            require(!partyA.consent, "Party A has already consented.");
        } else {
            require(!partyB.consent, "Party B has already consented.");
        }

        violationDetails = "Attempted assignment without consent";
        violationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Violated;
        emit StateTransition(State.Active, State.Violated);
        emit AttemptAssignment();
    }

    function milestonePayment(bool _milestone3Achieved, uint256 fund3) public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");
        require(_milestone3Achieved, "Milestone 3 not achieved.");

        milestone3PaymentStatus = true;
        milestone3Achieved = _milestone3Achieved;
        partyA.wallet.transfer(fund3);
        emit MilestonePayment();
    }

    function grantResearchLicense() public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        require(!milestone3Achieved || isTerminated, "Conditions not met for research license.");

        partyBResearchGranted = true;
        emit GrantResearchLicense();
    }

    function grantCommercialLicense() public onlyPartyB {
        require(currentState == State.Active, "Invalid state transition.");

        partyBCommercialLicense = true;
        emit GrantCommercialLicense();
    }

    function auditRight() public onlyPartyA {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > nextAuditDate, "Audit not yet due.");

        nextAuditDate += 365 days;
        auditStatus = "completed";
        emit AuditRight();
    }
}
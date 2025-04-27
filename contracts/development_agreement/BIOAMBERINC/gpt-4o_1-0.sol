// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    // Define states
    enum State { Draft, Active, Expired, Violated, Terminated }
    State public currentState;

    // Define parties
    struct Party {
        string name;
        address wallet;
        bool signed;
        string license;
        bool consent;
    }

    Party public partyA;
    Party public partyB;

    // Define variables
    uint256 public executionDate;
    uint256 public effectivePeriod = 4 * 365 days;
    uint256 public endDate;
    bool public isTerminated;
    uint256 public terminationDate;
    bool public isRenewed;
    uint256 public renewPeriod = 12 * 30 days;
    string public governingLaw = "Minnesota, USA";
    string public violationDetails;
    uint256 public violationDate;
    string public biocatalyst;
    uint256 public nextAuditDate;
    bool public milestone3Achieved;
    string public auditStatus = "inactive";

    // Events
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
    event StateTransition(State from, State to);

    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party("Bioamber", _partyAWallet, false, "", false);
        partyB = Party("Cargill", _partyBWallet, false, "", false);
        currentState = State.Draft;
    }

    modifier onlyInState(State state) {
        require(currentState == state, "Invalid state transition.");
        _;
    }

    modifier onlyParty(Party storage party) {
        require(msg.sender == party.wallet, "Unauthorized party.");
        _;
    }

    function signAgreement() public onlyInState(State.Draft) {
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        }
        if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextAuditDate = executionDate + 365 days;
            emit SignAgreement();
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function contractRenewalCheck(bool renewDecision) public onlyInState(State.Active) {
        require(block.timestamp < endDate, "Contract already ended.");
        require(!isTerminated, "Contract is terminated.");

        if (renewDecision) {
            isRenewed = true;
            endDate += renewPeriod;
        } else {
            terminationDate = block.timestamp;
            isTerminated = true;
            emit ContractRenewalCheck();
            currentState = State.Expired;
            emit StateTransition(State.Active, State.Expired);
        }
    }

    function evaluateBiocatalysts(string memory _biocatalyst) public onlyParty(partyA) onlyInState(State.Active) {
        require(keccak256(bytes(_biocatalyst)) != keccak256(bytes("E. coli")), "Valid biocatalyst.");

        violationDetails = "Attempted development of non-E. coli biocatalyst";
        violationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Violated;
        emit EvaluateBiocatalysts();
        emit StateTransition(State.Active, State.Violated);
    }

    function grantLicenseForB() public onlyParty(partyA) onlyInState(State.Active) {
        partyB.license = "exclusive, worldwide, royalty-free";
        emit GrantLicenseForB();
    }

    function grantLicenseForA() public onlyParty(partyB) onlyInState(State.Active) {
        partyA.license = "exclusive, royalty-free";
        emit GrantLicenseForA();
    }

    function grantAssignment() public onlyInState(State.Active) {
        if (msg.sender == partyA.wallet) {
            partyB.consent = true;
        } else if (msg.sender == partyB.wallet) {
            partyA.consent = true;
        }
        emit GrantAssignment();
    }

    function attemptAssignment() public onlyInState(State.Active) {
        if (msg.sender == partyA.wallet) {
            require(!partyA.consent, "Already consented.");
        } else if (msg.sender == partyB.wallet) {
            require(!partyB.consent, "Already consented.");
        }
        violationDetails = "Attempted assignment without consent";
        violationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Violated;
        emit AttemptAssignment();
        emit StateTransition(State.Active, State.Violated);
    }

    function milestonePayment(bool _milestone3Achieved, uint256 fund3) public onlyParty(partyB) onlyInState(State.Active) {
        require(_milestone3Achieved, "Milestone not achieved.");

        milestone3Achieved = _milestone3Achieved;
        safeTransfer(payable(partyA.wallet), fund3);
        emit MilestonePayment();
    }

    function grantResearchLicense() public onlyParty(partyA) onlyInState(State.Active) {
        require(!milestone3Achieved || isTerminated, "Milestone 3 must not be achieved or contract terminated.");

        emit GrantResearchLicense();
    }

    function grantCommercialLicense() public onlyParty(partyB) onlyInState(State.Active) {
        emit GrantCommercialLicense();
    }

    function auditRight() public onlyParty(partyA) onlyInState(State.Active) {
        require(block.timestamp > nextAuditDate, "Audit date not reached.");

        nextAuditDate += 365 days;
        auditStatus = "completed";
        emit AuditRight();
    }

    function safeTransfer(address payable recipient, uint256 amount) private {
        require(recipient != address(0), "Invalid recipient address.");
        require(amount > 0, "Amount must be greater than zero.");
        recipient.transfer(amount);
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractFSM {
    enum State { draft, active, expired, violated, terminated }
    State public currentState;
    
    struct Party {
        string name;
        address wallet;
        bool signed;
        string license;
        bool consent;
    }
    
    Party public partyA;
    Party public partyB;
    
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
    bool public milestone3PaymentStatus = false;
    string public auditStatus = "inactive";
    bool public partyBResearchGranted = false;
    bool public partyBCommercialLicense = false;
    
    event StateTransition(State from, State to);
    event sign_agreement();
    event contract_renewal_check(bool renewDecision, uint256 renewPeriod);
    event evaluate_biocatalysts(string biocatalyst);
    event grant_license_for_B();
    event grant_license_for_A();
    event grant_assignment(address assignor);
    event attempt_assignment(address assignor);
    event milestone_payment(bool milestone3Achieved, uint256 fund3);
    event grant_research_license();
    event grant_commercial_license();
    event audit_right();
    
    modifier onlySpecificParty(Party storage party) {
        require(msg.sender == party.wallet, "Unauthorized party.");
        _;
    }
    
    modifier onlyEitherParty() {
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        _;
    }
    
    constructor(address _partyAWallet, address _partyBWallet) {
        partyA = Party("Bioamber", _partyAWallet, false, "", false);
        partyB = Party("Cargill", _partyBWallet, false, "", false);
        currentState = State.draft;
    }
    
    function signAgreement() public onlyEitherParty {
        require(currentState == State.draft, "Invalid state transition.");
        
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }
        
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextAuditDate = executionDate + 365 days;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        
        emit sign_agreement();
    }
    
    function contractRenewalCheck(bool renewDecision, uint256 _renewPeriod) public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate && !isTerminated, "Contract expired or terminated.");
        
        if (renewDecision) {
            isRenewed = true;
            endDate += _renewPeriod;
        } else {
            isTerminated = true;
            terminationDate = block.timestamp;
            currentState = State.expired;
            emit StateTransition(State.active, State.expired);
        }
        
        emit contract_renewal_check(renewDecision, _renewPeriod);
    }
    
    function evaluateBiocatalysts(string memory _biocatalyst) public onlySpecificParty(partyA) {
        require(currentState == State.active, "Invalid state transition.");
        require(keccak256(abi.encodePacked(_biocatalyst)) != keccak256(abi.encodePacked("E. coli")), "Invalid biocatalyst.");
        
        violationDetails = "Attempted development of non-E. coli biocatalyst";
        violationDate = block.timestamp;
        isTerminated = true;
        currentState = State.violated;
        
        emit evaluate_biocatalysts(_biocatalyst);
        emit StateTransition(State.active, State.violated);
    }
    
    function grantLicenseForB() public onlySpecificParty(partyA) {
        require(currentState == State.active, "Invalid state transition.");
        partyB.license = "exclusive, worldwide, royalty-free";
        
        emit grant_license_for_B();
    }
    
    function grantLicenseForA() public onlySpecificParty(partyB) {
        require(currentState == State.active, "Invalid state transition.");
        partyA.license = "exclusive, royalty-free";
        
        emit grant_license_for_A();
    }
    
    function grantAssignment(address assignor, address assignee) public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        
        if (assignor == partyA.wallet) {
            require(msg.sender == partyA.wallet);
            if (assignee == partyB.wallet) {
                partyB.consent = true;
            }
        } else if (assignor == partyB.wallet) {
            require(msg.sender == partyB.wallet);
            if (assignee == partyA.wallet) {
                partyA.consent = true;
            }
        } else {
            revert("Invalid assignor.");
        }
        
        emit grant_assignment(assignor);
    }
    
    function attemptAssignment(address assignor) public onlyEitherParty {
        require(currentState == State.active, "Invalid state transition.");
        
        if (msg.sender == partyA.wallet) {
            require(!partyA.consent, "Party A's consent already granted.");
        } else if (msg.sender == partyB.wallet) {
            require(!partyB.consent, "Party B's consent already granted.");
        }
        
        violationDetails = "Attempted assignment without consent";
        violationDate = block.timestamp;
        isTerminated = true;
        currentState = State.violated;
        
        emit attempt_assignment(assignor);
        emit StateTransition(State.active, State.violated);
    }
    
    function milestonePayment(bool _milestone3Achieved, uint256 fund3) public onlySpecificParty(partyB) {
        require(currentState == State.active, "Invalid state transition.");
        require(_milestone3Achieved, "Milestone not achieved.");
        
        milestone3Achieved = _milestone3Achieved;
        milestone3PaymentStatus = true;
        
        (bool success, ) = payable(partyA.wallet).call{value: fund3}("");
        require(success, "Transfer failed.");
        
        emit milestone_payment(_milestone3Achieved, fund3);
    }
    
    function grantResearchLicense() public onlySpecificParty(partyA) {
        require(currentState == State.active, "Invalid state transition.");
        require(!milestone3Achieved || isTerminated, "Conditions not met for granting license.");
        
        partyBResearchGranted = true;
        emit grant_research_license();
    }
    
    function grantCommercialLicense() public onlySpecificParty(partyB) {
        require(currentState == State.active, "Invalid state transition.");
        
        partyBCommercialLicense = true;
        emit grant_commercial_license();
    }
    
    function auditRight() public onlySpecificParty(partyA) {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > nextAuditDate, "Audit period not reached.");
        
        nextAuditDate += 365 days;
        auditStatus = "completed";
        
        emit audit_right();
    }
}

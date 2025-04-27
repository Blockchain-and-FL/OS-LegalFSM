// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    enum State { Draft, Active, Expired, Violated, Terminated }
    State public state;

    address public partyA;
    address public partyB;
    
    struct Party {
        bool signed;
        string license;
        bool consent;
    }

    Party public partyADetails;
    Party public partyBDetails;

    uint public executionDate;
    uint public effectivePeriod = 4 * 365 days;
    uint public endDate;
    bool public isTerminated;
    uint public terminationDate;
    bool public isRenewed;
    uint public renewPeriod = 12 * 30 days;

    string public governingLaw = "Minnesota, USA";
    string public violationDetails;
    uint public violationDate;

    string public biocatalyst;
    uint public nextAuditDate;

    bool public milestone3Achieved;
    bool public milestone3PaymentStatus;
    bool public partyBResearchGranted;
    bool public partyBCommercialLicense;
    string public auditStatus;

    modifier onlyInState(State _state) {
        require(state == _state, "Invalid state");
        _;
    }

    modifier onlyPartyA() {
        require(msg.sender == partyA, "Not authorized. Only Party A");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Not authorized. Only Party B");
        _;
    }

    constructor(address _partyA, address _partyB) {
        partyA = _partyA;
        partyB = _partyB;
        state = State.Draft;
    }

    function signAgreement() public onlyInState(State.Draft) {
        require(msg.sender == partyA || msg.sender == partyB, "Not authorized");

        if (msg.sender == partyA) {
            partyADetails.signed = true;
        } else if (msg.sender == partyB) {
            partyBDetails.signed = true;
        }

        if (partyADetails.signed && partyBDetails.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            nextAuditDate = executionDate + 365 days;
            state = State.Active;
        }
    }

    function contractRenewalCheck(bool renewDecision, uint _renewPeriod) public onlyInState(State.Active) {
        require(block.timestamp < endDate && !isTerminated, "Contract expired or terminated");

        if (renewDecision) {
            isRenewed = true;
            endDate += _renewPeriod;
        } else {
            state = State.Expired;
            terminationDate = block.timestamp;
            isTerminated = true;
        }
    }

    function evaluateBiocatalysts(string memory _biocatalyst) public onlyPartyA onlyInState(State.Active) {
        require(keccak256(abi.encodePacked(_biocatalyst)) != keccak256(abi.encodePacked("E. coli")), "Invalid biocatalyst");

        biocatalyst = _biocatalyst;
        violationDetails = "Attempted development of non-E. coli biocatalyst";
        violationDate = block.timestamp;
        isTerminated = true;
        state = State.Violated;
    }

    function grantLicenseForB() public onlyPartyA onlyInState(State.Active) {
        partyBDetails.license = "exclusive, worldwide, royalty-free";
    }

    function grantLicenseForA() public onlyPartyB onlyInState(State.Active) {
        partyADetails.license = "exclusive, royalty-free";
    }

    function grantAssignment(bool consentForOther) public onlyInState(State.Active) {
        if (msg.sender == partyA) {
            partyBDetails.consent = consentForOther;
        } else if (msg.sender == partyB) {
            partyADetails.consent = consentForOther;
        }
    }

    function attemptAssignment() public onlyInState(State.Active) {
        if (msg.sender == partyA && !partyADetails.consent) {
            violationDetails = "Attempted assignment without consent";
            violationDate = block.timestamp;
            isTerminated = true;
            state = State.Violated;
        } else if (msg.sender == partyB && !partyBDetails.consent) {
            violationDetails = "Attempted assignment without consent";
            violationDate = block.timestamp;
            isTerminated = true;
            state = State.Violated;
        }
    }

    function milestonePayment(bool _milestone3Achieved, uint256 fund3) public payable onlyPartyB onlyInState(State.Active) {
        require(_milestone3Achieved, "Milestone not achieved");
        
        milestone3PaymentStatus = true;
        milestone3Achieved = _milestone3Achieved;
        address payable receiver = payable(partyA);
        receiver.transfer(fund3);
    }

    function grantResearchLicense() public onlyPartyA onlyInState(State.Active) {
        require(!milestone3Achieved || isTerminated, "Invalid state for research license");
        partyBResearchGranted = true;
    }

    function grantCommercialLicense() public onlyPartyB onlyInState(State.Active) {
        partyBCommercialLicense = true;
    }
    
    function auditRight() public onlyPartyA onlyInState(State.Active) {
        require(block.timestamp > nextAuditDate, "Audit date not reached");

        nextAuditDate += 365 days;
        auditStatus = "completed";
    }
}

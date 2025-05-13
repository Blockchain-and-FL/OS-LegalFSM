pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, completed }
    State public currentState;

    address public partyA;
    address public partyB;
    string public partyAName;
    string public partyBName;
    bool public partyASigned;
    bool public partyBSigned;
    uint public executionDate;
    uint public effectivePeriod;
    bool public isRenewed;
    uint public renewPeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public minimumRoyaltyFee;
    uint[] public royaltyPaymentHistory;
    string public violationDetails;
    uint public violationDate;
    bool public isTerminated;
    uint public guaranteedSalesTarget;
    uint public insuranceCoverageRequired;
    uint public actualSales;
    uint public developmentCost;
    bool public IPLicenseOffered;
    uint public IPDate;

    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event breach_sales_target();
    event pay_royalty_fee();
    event offer_ip_license();
    event use_intellectual_property();
    event provide_insurance_proof();
    event StateTransition(State from, State to);

    constructor() {
        partyAName = "T&B";
        partyBName = "LEA";
        partyASigned = false;
        partyBSigned = false;
        executionDate = 1671746400; // 2023-12-23
        effectivePeriod = 1825 days; // 5 years
        isRenewed = false;
        renewPeriod = 1825 days; // 5 years
        terminationNoticePeriod = 90 days;
        terminationNoticeDate = 0;
        terminationDate = 0;
        minimumRoyaltyFee = 200000;
        royaltyPaymentHistory = [];
        violationDetails = "";
        violationDate = 0;
        isTerminated = false;
        guaranteedSalesTarget = 1000000;
        insuranceCoverageRequired = 10000000;
        actualSales = 0;
        developmentCost = 0;
        IPLicenseOffered = false;
        IPDate = 0;
        currentState = State.draft;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            uint endDate = executionDate + effectivePeriod;
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > executionDate + effectivePeriod, "Contract not yet due for renewal.");
        require(!isTerminated, "Contract already terminated.");
        isRenewed = true;
        uint endDate = executionDate + effectivePeriod + renewPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < executionDate + effectivePeriod - terminationNoticePeriod, "Termination notice period has passed.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < executionDate + effectivePeriod, "Contract already terminated.");
        require(terminationNoticeDate != 0, "Termination notice not yet sent.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function breachSalesTarget(uint _actualSales) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(block.timestamp > executionDate + 365 days, "Sales target not yet due.");
        require(_actualSales < guaranteedSalesTarget, "Sales target met.");
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit breach_sales_target();
        emit StateTransition(State.active, State.terminated);
    }

    function payRoyaltyFee(uint _monthlyFee, uint _monthlyRoyaltyFee, uint _salesRoyaltyFee) public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > executionDate + 6 * 30 days, "Royalty fee not yet due.");
        if (_monthlyFee > _monthlyRoyaltyFee && _monthlyFee > _salesRoyaltyFee && _monthlyFee > minimumRoyaltyFee) {
            payable(partyA).transfer(_monthlyFee);
        }
        royaltyPaymentHistory.push(_monthlyFee);
        emit pay_royalty_fee();
    }

    function notifyTerminationAgain() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(royaltyPaymentHistory.length >= 6, "Royalty payment history not yet sufficient.");
        uint sum = 0;
        for (uint i = 0; i < 6; i++) {
            sum += royaltyPaymentHistory[royaltyPaymentHistory.length - i - 1];
        }
        require(sum < minimumRoyaltyFee * 6, "Royalty payment history sufficient.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit notify_termination();
        emit StateTransition(State.active, State.terminated);
    }

    function offerIPLicense(uint[] memory _IPDetails, uint _developmentCost) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp > executionDate && block.timestamp < executionDate + effectivePeriod, "IP license not yet due.");
        IPLicenseOffered = true;
        IPDate = block.timestamp;
        developmentCost = _developmentCost;
        emit offer_ip_license();
    }

    function useIntellectualProperty() public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA, "Unauthorized party.");
        require(IPLicenseOffered, "IP license not yet offered.");
        require(block.timestamp > IPDate && block.timestamp < IPDate + 90 days, "IP license not yet usable.");
        payable(partyB).transfer(developmentCost);
        emit use_intellectual_property();
    }

    function provideInsuranceProof(uint _insuranceProof, uint _insuranceCoverage) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB, "Unauthorized party.");
        require(_insuranceCoverage >= insuranceCoverageRequired, "Insurance coverage insufficient.");
        emit provide_insurance_proof();
    }
}

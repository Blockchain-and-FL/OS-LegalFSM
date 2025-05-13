pragma solidity ^0.8.0;

contract Agreement {
    enum State { draft, active, terminated, completed }
    State public currentState;
    address public partyA;
    address public partyB;
    mapping (address => bool) public wallets;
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

    constructor(string memory _partyAName, string memory _partyBName) {
        partyA = payable(msg.sender);
        partyB = payable(msg.sender);
        wallets[partyA] = true;
        wallets[partyB] = true;
        executionDate = block.timestamp + 15768000; // 2023-12-23 in seconds
        effectivePeriod = 15768000 * 365 * 5; // 5 years in seconds
        isRenewed = false;
        renewPeriod = 15768000 * 365 * 5; // 5 years in seconds
        terminationNoticePeriod = 7776000; // 90 days in seconds
        terminationNoticeDate = 0;
        terminationDate = 0;
        minimumRoyaltyFee = 200000 * (10**18); // 200000 USD in wei
        guaranteedSalesTarget = 1000000 * (10**18); // 1000000 USD in wei
        insuranceCoverageRequired = 10000000 * (10**18); // 10000000 USD in wei
        actualSales = 0;
        developmentCost = 0;
        IPLicenseOffered = false;
        IPDate = 0;
        currentState = State.draft;
    }

    modifier onlyPartyA {
        require(msg.sender == partyA, "Unauthorized party.");
        _;
    }

    modifier onlyPartyB {
        require(msg.sender == partyB, "Unauthorized party.");
        _;
    }

    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA) {
            wallets[partyA] = true;
        } else if (msg.sender == partyB) {
            wallets[partyB] = true;
        }
        if (wallets[partyA] && wallets[partyB]) {
            executionDate = block.timestamp + effectivePeriod;
        }
        currentState = State.active;
        emit sign_agreement();
        emit StateTransition(State.draft, State.active);
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > executionDate, "Renewal period not reached.");
        require(!isTerminated, "Contract already terminated.");
        isRenewed = true;
        executionDate += renewPeriod;
        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        require(block.timestamp < executionDate - terminationNoticePeriod, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < executionDate, "Contract already terminated.");
        require(terminationNoticeDate != 0, "Termination notice not sent.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function breachSalesTarget(uint _actualSales) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > executionDate + 365 days, "Sales target not reached yet.");
        require(_actualSales < guaranteedSalesTarget, "Sales target not breached.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit breach_sales_target();
        emit StateTransition(State.active, State.terminated);
    }

    function payRoyaltyFee(uint _monthlyFee, uint _monthlyRoyaltyFee, uint _salesRoyaltyFee) public onlyPartyB payable {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > executionDate + 6 * 30 days, "Royalty fee payment not due yet.");
        if (_monthlyFee > _monthlyRoyaltyFee && _monthlyFee > _salesRoyaltyFee && _monthlyFee > minimumRoyaltyFee) {
            transferTo(partyA, _monthlyFee);
        }
        royaltyPaymentHistory.push(_monthlyFee);
        emit pay_royalty_fee();
    }

    function notifyTerminationAgain() public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(royaltyPaymentHistory.length < 6 || royaltyPaymentHistory[royaltyPaymentHistory.length - 1] < minimumRoyaltyFee, "Royalty payment history not breached.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit notify_termination_again();
        emit StateTransition(State.active, State.terminated);
    }

    function offerIPLicense(string memory _IPDetails, uint _developmentCost) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < executionDate + effectivePeriod, "License offer period not reached.");
        IPLicenseOffered = true;
        IPDate = block.timestamp;
        developmentCost = _developmentCost;
        emit offer_ip_license();
    }

    function useIntellectualProperty() public onlyPartyA payable {
        require(currentState == State.active, "Invalid state transition.");
        require(IPLicenseOffered, "IP license not offered.");
        require(block.timestamp < IPDate + 90 days, "IP usage period passed.");
        transferTo(partyB, developmentCost);
        emit use_intellectual_property();
    }

    function provideInsuranceProof(string memory _insuranceProof, uint _insuranceCoverage) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(_insuranceCoverage >= insuranceCoverageRequired, "Insurance coverage not sufficient.");
        emit provide_insurance_proof();
    }

    function transferTo(address payable _to, uint _amount) internal {
        (bool success, ) = _to.call{ value: _amount }("");
        require(success, "Transfer failed.");
    }

    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event breach_sales_target();
    event pay_royalty_fee();
    event notify_termination_again();
    event offer_ip_license();
    event use_intellectual_property();
    event provide_insurance_proof();
    event StateTransition(State, State);
}

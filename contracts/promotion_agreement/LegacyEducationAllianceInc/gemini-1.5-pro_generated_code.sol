pragma solidity ^0.8.0;

contract LicensingAgreement {

    enum State { draft, active, terminated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public effectivePeriod;
    bool public isRenewed;
    uint256 public renewPeriod;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public minimumRoyaltyFee;
    uint256[] public royaltyPaymentHistory;
    string public violationDetails;
    uint256 public violationDate;
    bool public isTerminated;
    uint256 public guaranteedSalesTarget;
    uint256 public insuranceCoverageRequired;
    uint256 public actualSales;
    uint256 public developmentCost;
    bool public IPLicenseOffered;
    uint256 public IPDate;


    event StateTransition(State from, State to);
    event sign_agreement();
    event contract_renewal_check();
    event notify_termination();
    event terminate_agreement();
    event breach_sales_target();
    event pay_royalty_fee();
    event offer_ip_license();
    event use_intellectual_property();
    event provide_insurance_proof();



    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA.name = "T&B";
        partyB.name = "LEA";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        executionDate = 1708684800; // "2023-12-23"
        effectivePeriod = 5 * 365 days;
        renewPeriod = 5 * 365 days;
        terminationNoticePeriod = 90 days;
        minimumRoyaltyFee = 200000 * 10**18; // USD, assuming 18 decimals
        guaranteedSalesTarget = 1000000 * 10**18; 
        insuranceCoverageRequired = 10000000 * 10**18; // USD, assuming 18 decimals
        currentState = State.draft;
    }


    function transferTo(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }



    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }

        emit sign_agreement();
    }

    function contractRenewalCheck() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met.");

        isRenewed = true;
        endDate = endDate + renewPeriod;

        emit contract_renewal_check();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < endDate - terminationNoticePeriod, "Too late for termination notice.");

        terminationNoticeDate = block.timestamp;

        emit notify_termination();
    }


    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Termination conditions not met.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit terminate_agreement();
    }

    function breachSalesTarget(uint256 _actualSales) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(block.timestamp > executionDate + 365 days && _actualSales < guaranteedSalesTarget, "Sales target breach conditions not met.");

        actualSales = _actualSales; // Store provided actual sales
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit breach_sales_target();
    }


    function payRoyaltyFee(uint256 monthlyFee, uint256 monthlyRoyaltyFee, uint256 salesRoyaltyFee) public payable{
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > executionDate + 6 * 30 days , "Royalty payment period not reached.");

        uint256 feeToPay = monthlyFee;


        if (monthlyFee > monthlyRoyaltyFee  && monthlyFee > salesRoyaltyFee && monthlyFee > minimumRoyaltyFee) {
           transferTo(partyA.wallet, feeToPay);
        }


        royaltyPaymentHistory.push(feeToPay);
        emit pay_royalty_fee();
    }


    function notifyTerminationForLowRoyalty() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        //Simplified check (last 6 payments less than minimum)
        require(royaltyPaymentHistory.length >= 6, "Not enough royalty payments to evaluate.");


        bool belowMinimum = true;
        for(uint256 i = royaltyPaymentHistory.length - 6; i < royaltyPaymentHistory.length; i++) {
            if (royaltyPaymentHistory[i] >= minimumRoyaltyFee) {
                   belowMinimum = false;
                   break;
            }
        }

        require(belowMinimum, "Royalty payments meet minimum requirements.");


        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit StateTransition(State.active, State.terminated);
        emit notify_termination();

    }




    function offerIpLicense(string memory IPDetails, uint256 _developmentCost) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= endDate, "Effective period expired.");

        IPLicenseOffered = true;
        IPDate = block.timestamp;
        developmentCost = _developmentCost; // Store the provided development cost.
        emit offer_ip_license();
    }



    function useIntellectualProperty() public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(IPLicenseOffered && block.timestamp <= IPDate + 90 days, "IP License not offered or time expired.");


        transferTo(partyB.wallet, developmentCost);


        emit use_intellectual_property();
    }



    function provideInsuranceProof(string memory insuranceProof, uint256 insuranceCoverage) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(insuranceCoverage >= insuranceCoverageRequired, "Insufficient insurance coverage.");


        emit provide_insurance_proof();
    }



}
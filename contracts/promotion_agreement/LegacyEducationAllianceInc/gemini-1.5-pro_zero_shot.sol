pragma solidity ^0.8.0;

contract LicensingAgreement {

    struct Party {
        string name;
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


    enum State { Draft, Active, Terminated }
    State public currentState;

    constructor() {
        partyA.name = "T&B";
        partyB.name = "LEA";
        executionDate = 1708499200; //"2023-12-23"
        effectivePeriod = 5 * 365 days;
        renewPeriod = 5 * 365 days;
        terminationNoticePeriod = 90 days;
        minimumRoyaltyFee = 200000 * 10**18; // Assuming 18 decimals for USD
        guaranteedSalesTarget = 1000000;
        insuranceCoverageRequired = 10000000 * 10**18; // Assuming 18 decimals for USD
        currentState = State.Draft;
    }

    function signAgreement() external {
        require(currentState == State.Draft, "Not in Draft state");

        if (msg.sender == bytes32(bytes(partyA.name))) {
            partyA.signed = true;
        } else if (msg.sender == bytes32(bytes(partyB.name))) {
            partyB.signed = true;
        } else {
            revert("Invalid signer");
        }

        if (partyA.signed && partyB.signed) {
            endDate = executionDate + effectivePeriod;
            currentState = State.Active;
        }
    }

    function contractRenewalCheck() external {
        require(currentState == State.Active, "Not in Active state");
        require(block.timestamp > endDate && !isTerminated, "Renewal conditions not met");

        isRenewed = true;
        endDate = endDate + renewPeriod;
    }

    function notifyTermination() external {
        require(currentState == State.Active, "Not in Active state");

        if (block.timestamp < endDate - terminationNoticePeriod ) {
             terminationNoticeDate = block.timestamp;
        } else if (msg.sender == bytes32(bytes(partyA.name)) && checkRoyaltyViolation()) {
            terminationDate = block.timestamp;
            isTerminated = true;
            currentState = State.Terminated;
        } else {
           revert("Invalid Termination Request");
        }

    }




    function terminateAgreement() external {
        require(currentState == State.Active, "Not in Active state");
        require(block.timestamp < endDate && terminationNoticeDate != 0, "Termination conditions not met");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
    }


    function breachSalesTarget(uint256 _actualSales) external {
        require(currentState == State.Active, "Not in Active state");
        require(msg.sender == bytes32(bytes(partyA.name)), "Only partyA can trigger this event.");
        require(block.timestamp > executionDate + 365 days && _actualSales < guaranteedSalesTarget, "Breach conditions not met");

        actualSales = _actualSales;
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.Terminated;
    }

    function payRoyaltyFee(uint256 monthlyFee, uint256 monthlyRoyaltyFee, uint256 salesRoyaltyFee) external {
        require(currentState == State.Active, "Not in Active state");
        require(msg.sender == bytes32(bytes(partyB.name)), "Only Party B can pay.");
        require(block.timestamp > executionDate + 6 * 30 days, "Payment period not reached");

        uint256 minFee = monthlyFee > monthlyRoyaltyFee ? monthlyFee : monthlyRoyaltyFee;
        minFee = minFee > salesRoyaltyFee ? minFee : salesRoyaltyFee;
        minFee = minFee > minimumRoyaltyFee ? minFee : minimumRoyaltyFee;


            royaltyPaymentHistory.push(monthlyFee);



    }


    function checkRoyaltyViolation() internal view returns (bool) {
        if (royaltyPaymentHistory.length < 6) {
            return false;
        }

        for (uint256 i = royaltyPaymentHistory.length - 6; i < royaltyPaymentHistory.length; i++) {
            if (royaltyPaymentHistory[i] >= minimumRoyaltyFee) {
                return false; // At least one payment met the minimum
            }
        }

        return true; // None of the last 6 payments met the minimum
    }

    function offerIpLicense(string calldata  _IPDetails, uint256 _developmentCost) external {
        require(currentState == State.Active, "Not in Active State");
        require(msg.sender == bytes32(bytes(partyB.name)), "Only PartyB can offer.");
        require(block.timestamp < endDate,"Effective period should not be reached");
        IPLicenseOffered = true;
        IPDate = block.timestamp;
        developmentCost = _developmentCost;

    }

    function useIntellectualProperty() external {
        require(currentState == State.Active, "Not in Active State");
        require(msg.sender == bytes32(bytes(partyA.name)), "Only PartyA can use.");
        require(IPLicenseOffered && block.timestamp <= IPDate + 90 days,"use IP condition not met");



    }


    function provideInsuranceProof(string calldata _insuranceProof, uint256 _insuranceCoverage) external {
        require(currentState == State.Active, "not in Active state");
        require(msg.sender == bytes32(bytes(partyB.name)),"Only PartyB can provide.");
        require(_insuranceCoverage >= insuranceCoverageRequired, "Coverage amount should be larger.");


    }
}
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract LicenseAgreement {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public licensor;
    Party public licensee;

    uint public signDate;
    uint public effectiveDate;
    uint public initialTerm = 10 * 365 days;
    uint public patentExpiryDate;
    uint public endDate;
    uint public terminationDate;
    uint public auditRequestedDate;
    uint public breachDate;
    uint public terminationNoticeDate;

    bool public controlChangeLicensor;
    bool public controlChangeLicensee;
    bool public terminationNotice;
    bool public marketAuthorizationTransfer;
    bool public audited;
    bool public isTerminated;
    bool public allowSellRemain = true;

    string public breachDetails;
    address public breachParty;

    mapping(string => uint) public royaltyRates;

    event StateTransition(State from, State to);
    event SignContract();
    event SetPatentExpiry();
    event AutoTerminateAgreement();
    event ChangeOfControl();
    event PayRoyalty();
    event NotifyTermination();
    event TerminateContract();
    event SellRemainingStock();
    event TransferMarketAuthorization();
    event RequestAudit();
    event CompleteAudit();
    event BreachContract();
    event RemedyBreach();
    event BreachUnremedied();

    constructor(address _licensorWallet, address _licenseeWallet) {
        licensor = Party("LicensorCorp", _licensorWallet, false);
        licensee = Party("LicenseeInc", _licenseeWallet, false);
        currentState = State.Draft;

        royaltyRates["<$10M"] = 7;
        royaltyRates["$10M-$20M"] = 8;
        royaltyRates["$20M-$30M"] = 9;
        royaltyRates[">$30M"] = 10;
    }

    modifier onlyState(State requiredState) {
        require(currentState == requiredState, "Invalid state transition.");
        _;
    }

    modifier onlyParty(address party) {
        require(msg.sender == party, "Unauthorized party.");
        _;
    }

    function signContract() public onlyState(State.Draft) {
        if (msg.sender == licensor.wallet) {
            licensor.signed = true;
        } else if (msg.sender == licensee.wallet) {
            licensee.signed = true;
        }

        if (licensor.signed && licensee.signed) {
            signDate = block.timestamp;
            effectiveDate = signDate;
            endDate = effectiveDate + initialTerm;
            currentState = State.Active;
            emit SignContract();
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function setPatentExpiry(uint _patentExpiryDate) public onlyState(State.Active) onlyParty(licensee.wallet) {
        patentExpiryDate = _patentExpiryDate;
        if (endDate < patentExpiryDate) {
            endDate = patentExpiryDate;
        }
        emit SetPatentExpiry();
    }

    function autoTerminateAgreement() public onlyState(State.Active) {
        require(block.timestamp > endDate, "End date not reached.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit AutoTerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function changeOfControl(string memory controlChangeParty) public onlyState(State.Active) {
        if (keccak256(abi.encodePacked(controlChangeParty)) == keccak256(abi.encodePacked(licensor.name))) {
            controlChangeLicensor = true;
            // Licensee has right to terminate
        } else if (keccak256(abi.encodePacked(controlChangeParty)) == keccak256(abi.encodePacked(licensee.name))) {
            controlChangeLicensee = true;
            isTerminated = true;
            terminationDate = block.timestamp;
            currentState = State.Terminated;
            emit StateTransition(State.Active, State.Terminated);
        }
        emit ChangeOfControl();
    }

    function payRoyalty(uint annualNetSales) public onlyState(State.Active) onlyParty(licensee.wallet) {
        uint royalty;
        if (annualNetSales < 10 * 10**6) {
            royalty = (annualNetSales * royaltyRates["<$10M"]) / 100;
        } else if (annualNetSales <= 20 * 10**6) {
            royalty = (annualNetSales * royaltyRates["$10M-$20M"]) / 100;
        } else if (annualNetSales <= 30 * 10**6) {
            royalty = (annualNetSales * royaltyRates["$20M-$30M"]) / 100;
        } else {
            royalty = (annualNetSales * royaltyRates[">$30M"]) / 100;
        }
        payable(licensor.wallet).transfer(royalty);
        emit PayRoyalty();
    }

    function notifyTermination() public onlyState(State.Active) {
        require(block.timestamp < endDate, "End date passed.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateContract() public onlyState(State.Active) {
        require(terminationNoticeDate != 0, "No termination notice.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit TerminateContract();
        emit StateTransition(State.Active, State.Terminated);
    }

    function sellRemainingStock() public onlyState(State.Terminated) onlyParty(licensee.wallet) {
        if (block.timestamp <= terminationDate + 6 months) {
            allowSellRemain = true;
        } else {
            allowSellRemain = false;
        }
        emit SellRemainingStock();
    }

    function transferMarketAuthorization() public onlyState(State.Terminated) onlyParty(licensee.wallet) {
        require(block.timestamp <= terminationDate + 90 days, "Transfer period expired.");
        marketAuthorizationTransfer = true;
        emit TransferMarketAuthorization();
    }

    function requestAudit() public onlyState(State.Active) onlyParty(licensor.wallet) {
        require(block.timestamp <= endDate + 10 * 365 days, "Audit request period expired.");
        auditRequestedDate = block.timestamp;
        emit RequestAudit();
    }

    function completeAudit() public onlyState(State.Active) onlyParty(licensor.wallet) {
        require(auditRequestedDate != 0, "Audit not requested.");
        audited = true;
        emit CompleteAudit();
    }

    function breachContract(string memory breachType) public onlyState(State.Active) {
        breachDate = block.timestamp;
        breachParty = msg.sender;
        breachDetails = breachType;
        emit BreachContract();
    }

    function remedyBreach() public {
        require(msg.sender == breachParty, "Unauthorized party.");
        require(block.timestamp <= breachDate + 60 days, "Remedy period expired.");
        breachDetails = "";
        breachParty = address(0);
        emit RemedyBreach();
    }

    function breachUnremedied() public onlyState(State.Active) {
        require(block.timestamp > breachDate + 60 days, "Remedy period not expired.");
        require(bytes(breachDetails).length != 0, "Breach already remedied.");
        isTerminated = true;
        currentState = State.Violated;
        emit BreachUnremedied();
        emit StateTransition(State.Active, State.Violated);
    }
}
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract LicensingFSM {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState = State.Draft;

    struct Party {
        string name;
        address wallet;
        bool signed;
        bool controlChange;
    }

    Party public licensor = Party("LicensorCorp", address(0), false, false);
    Party public licensee = Party("LicenseeInc", address(0), false, false);

    uint256 public signDate;
    uint256 public effectiveDate;
    uint256 public initialTerm = 10 * 365 days;
    uint256 public patentExpiryDate;
    uint256 public endDate;
    uint256 public terminationDate;
    uint256 public terminationNoticeDate;
    uint256 public auditRequestedDate;
    uint256 public breachDate;

    bool public isTerminated = false;
    bool public allowSellRemain = true;
    bool public marketAuthorizationTransfer = false;
    bool public audited = false;
    string public breachDetails;
    address public breachParty;

    mapping(string => uint8) public royaltyRates;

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

    constructor() {
        royaltyRates["<$10M"] = 7;
        royaltyRates["$10M-$20M"] = 8;
        royaltyRates["$20M-$30M"] = 9;
        royaltyRates[">$30M"] = 10;
    }

    modifier onlyParty() {
        require(msg.sender == licensor.wallet || msg.sender == licensee.wallet, "Unauthorized party.");
        _;
    }

    function signContract() public onlyParty {
        require(currentState == State.Draft, "Invalid state transition.");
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
            emit StateTransition(State.Draft, State.Active);
        }
        
        emit SignContract();
    }

    function setPatentExpiry(uint256 _patentExpiryDate) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == licensee.wallet, "Unauthorized party.");
        patentExpiryDate = _patentExpiryDate;
        if (_patentExpiryDate > endDate) {
            endDate = _patentExpiryDate;
        }
        emit SetPatentExpiry();
    }

    function autoTerminateAgreement() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > endDate, "EndDate not reached.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
        emit AutoTerminateAgreement();
    }

    function changeOfControl(string memory _controlChangeParty) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");

        if (keccak256(abi.encodePacked(_controlChangeParty)) == keccak256(abi.encodePacked(licensor.name))) {
            licensor.controlChange = true;
            emit ChangeOfControl();
        } else if (keccak256(abi.encodePacked(_controlChangeParty)) == keccak256(abi.encodePacked(licensee.name))) {
            licensee.controlChange = true;
            currentState = State.Terminated;
            isTerminated = true;
            terminationDate = block.timestamp;
            emit StateTransition(State.Active, State.Terminated);
            emit ChangeOfControl();
        }
    }

    function payRoyalty(uint256 annualNetSales) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == licensee.wallet, "Unauthorized party.");
        
        uint256 rate;
        if (annualNetSales < 10_000_000) {
            rate = royaltyRates["<$10M"];
        } else if (annualNetSales <= 20_000_000) {
            rate = royaltyRates["$10M-$20M"];
        } else if (annualNetSales <= 30_000_000) {
            rate = royaltyRates["$20M-$30M"];
        } else {
            rate = royaltyRates[">$30M"];
        }

        uint256 royalty = (annualNetSales * rate) / 100;
        safeTransfer(payable(licensor.wallet), royalty);

        emit PayRoyalty();
    }

    function notifyTermination() public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < endDate, "EndDate has passed.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateContract() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not given.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
        emit TerminateContract();
    }

    function sellRemainingStock() public {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(msg.sender == licensee.wallet, "Unauthorized party.");
        
        if (block.timestamp <= terminationDate + 6 months) {
            allowSellRemain = true;
        } else {
            allowSellRemain = false;
        }
        emit SellRemainingStock();
    }

    function transferMarketAuthorization() public {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(msg.sender == licensee.wallet, "Unauthorized party.");
        require(block.timestamp <= terminationDate + 90 days, "Authorization transfer period passed.");
        
        marketAuthorizationTransfer = true;
        emit TransferMarketAuthorization();
    }

    function requestAudit() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == licensor.wallet, "Unauthorized party.");
        require(block.timestamp <= endDate + 10 * 365 days, "Audit request deadline passed.");
        
        auditRequestedDate = block.timestamp;
        emit RequestAudit();
    }

    function completeAudit() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == licensor.wallet, "Unauthorized party.");
        require(auditRequestedDate != 0, "Audit not requested.");
        
        audited = true;
        emit CompleteAudit();
    }

    function breachContract(string memory breachType) public onlyParty {
        require(currentState == State.Active, "Invalid state transition.");
        breachDate = block.timestamp;
        breachParty = msg.sender;
        breachDetails = breachType;
        emit BreachContract();
    }

    function remedyBreach() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == breachParty, "Unauthorized party.");
        require(block.timestamp <= breachDate + 60 days, "Remedy period has expired.");
        
        breachDetails = "";
        breachParty = address(0);
        emit RemedyBreach();
    }

    function breachUnremedied() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > breachDate + 60 days, "Remedy period not passed.");
        require(bytes(breachDetails).length != 0, "Breach already cleared.");
        
        isTerminated = true;
        currentState = State.Violated;
        emit StateTransition(State.Active, State.Violated);
        emit BreachUnremedied();
    }

    function safeTransfer(address payable recipient, uint256 amount) internal {
        require(amount > 0, "Transfer amount must be greater than zero.");
        (bool success,) = recipient.call{value: amount}("");
        require(success, "Failed to transfer funds.");
    }
}

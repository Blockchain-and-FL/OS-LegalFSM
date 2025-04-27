pragma solidity ^0.8.0;

contract LicenseAgreement {
    enum State { Draft, Active, Terminated, Violated }

    address public licensorWallet;
    address public licenseeWallet;
    bytes32 public licensorName;
    bytes32 public licenseeName;
    bool public licensorSigned;
    bool public licenseeSigned;
    uint public signDate;
    uint public effectiveDate;
    uint public endDate;
    uint public patentExpiryDate;
    uint public terminationDate;
    uint public terminationNoticeDate;
    bool public controlChangeLicensor;
    bool public controlChangeLicensee;
    bool public terminationNotice;
    bool public marketAuthorizationTransfer;
    uint public auditRequestedDate;
    bool public audited;
    bytes32 public breachDetails;
    uint public breachDate;
    bool public isTerminated;
    bool public allowSellRemain;

    mapping(bytes32 => uint) public royaltyRates;

    event SignContract(bytes32 indexed actor);
    event SetPatentExpiry(uint indexed patentExpiryDate);
    event AutoTerminateAgreement();
    event ChangeOfControl(bytes32 indexed controlChangeParty);
    event PayRoyalty(uint indexed royaltyAmount);
    event NotifyTermination();
    event TerminateContract();
    event SellRemainingStock();
    event TransferMarketAuthorization();
    event RequestAudit();
    event CompleteAudit();
    event BreachContract(bytes32 indexed breachType);
    event RemedyBreach();
    event BreachUnremedied();

    constructor() {
        licensorName = "LicensorCorp";
        licenseeName = "LicenseeInc";
        licensorSigned = false;
        licenseeSigned = false;
        signDate = 0;
        effectiveDate = 0;
        endDate = 0;
        patentExpiryDate = 0;
        terminationDate = 0;
       terminationNoticeDate = 0;
        controlChangeLicensor = false;
        controlChangeLicensee = false;
        terminationNotice = false;
        marketAuthorizationTransfer = false;
        auditRequestedDate = 0;
        audited = false;
        breachDetails = "";
        breachDate = 0;
        isTerminated = false;
        allowSellRemain = true;
        royaltyRates["<$10M"] = 7;
        royaltyRates["$10M-$20M"] = 8;
        royaltyRates["$20M-$30M"] = 9;
        royaltyRates[">$30M"] = 10;
        currentState = State.Draft;
    }

    function signContract(bytes32 actor) public {
        require(currentState == State.Draft, "Invalid state transition.");
        require(msg.sender == licensorWallet || msg.sender == licenseeWallet, "Unauthorized party.");
        if (actor == licensorName) {
            licensorSigned = true;
        } else if (actor == licenseeName) {
            licenseeSigned = true;
        }
        if (licensorSigned && licenseeSigned) {
            signDate = block.timestamp;
            effectiveDate = signDate;
            endDate = effectiveDate + 10 * 365 days;
        }
        emit SignContract(actor);
        emit StateTransition(State.Draft, State.Active);
        currentState = State.Active;
    }

    function setPatentExpiry(uint patentExpiryDate_) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == licenseeWallet, "Unauthorized party.");
        patentExpiryDate = patentExpiryDate_;
        endDate = max(endDate, patentExpiryDate_);
        emit SetPatentExpiry(patentExpiryDate_);
    }

    function autoTerminateAgreement() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > endDate, "Agreement not terminated.");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit AutoTerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
        currentState = State.Terminated;
    }

    function changeOfControl(bytes32 controlChangeParty) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == licensorWallet || msg.sender == licenseeWallet, "Unauthorized party.");
        if (controlChangeParty == licensorName) {
            controlChangeLicensor = true;
        } else if (controlChangeParty == licenseeName) {
            controlChangeLicensee = true;
            terminationDate = block.timestamp;
            isTerminated = true;
            emit StateTransition(State.Active, State.Terminated);
            currentState = State.Terminated;
        }
        emit ChangeOfControl(controlChangeParty);
    }

    function payRoyalty(uint annualNetSales) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == licenseeWallet, "Unauthorized party.");
        uint royaltyAmount = calculateRoyalty(annualNetSales);
        safeTransfer(payable(licensorWallet), royaltyAmount);
        emit PayRoyalty(royaltyAmount);
    }

    function notifyTermination() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp < endDate, "Termination notice invalid.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateContract() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "No termination notice.");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit TerminateContract();
        emit StateTransition(State.Active, State.Terminated);
        currentState = State.Terminated;
    }

    function sellRemainingStock() public {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(msg.sender == licenseeWallet, "Unauthorized party.");
        if (block.timestamp <= terminationDate + 6 months) {
            allowSellRemain = true;
        } else {
            allowSellRemain = false;
        }
        emit SellRemainingStock();
    }

    function transferMarketAuthorization() public {
        require(currentState == State.Terminated, "Invalid state transition.");
        require(msg.sender == licenseeWallet, "Unauthorized party.");
        require(block.timestamp <= terminationDate + 90 days, "Authorization transfer invalid.");
        marketAuthorizationTransfer = true;
        emit TransferMarketAuthorization();
    }

    function requestAudit() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == licensorWallet, "Unauthorized party.");
        require(block.timestamp < effectiveDate + 10 years, "Audit request invalid.");
        auditRequestedDate = block.timestamp;
        emit RequestAudit();
    }

    function completeAudit() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == licensorWallet, "Unauthorized party.");
        require(auditRequestedDate != 0, "No audit requested.");
        audited = true;
        emit CompleteAudit();
    }

    function breachContract(bytes32 breachType) public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == licensorWallet || msg.sender == licenseeWallet, "Unauthorized party.");
        breachDate = block.timestamp;
        breachDetails = breachType;
        emit BreachContract(breachType);
    }

    function remedyBreach() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(msg.sender == breachParty, "Unauthorized party.");
        require(block.timestamp <= breachDate + 60 days, "Remedy breach invalid.");
        breachDetails = "";
        breachParty = address(0);
        emit RemedyBreach();
    }

    function breachUnremedied() public {
        require(currentState == State.Active, "Invalid state transition.");
        require(block.timestamp > breachDate + 60 days && breachDetails != "", "Breach unremedied invalid.");
        isTerminated = true;
        emit BreachUnremedied();
        emit StateTransition(State.Active, State.Violated);
        currentState = State.Violated;
    }

    function calculateRoyalty(uint annualNetSales) internal returns (uint) {
        // Calculate royalty based on royaltyRates
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        // Safe transfer implementation
    }
}

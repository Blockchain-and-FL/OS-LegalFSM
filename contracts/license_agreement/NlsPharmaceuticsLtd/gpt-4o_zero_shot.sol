// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract LicenseAgreementFSM {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    // Contract variables
    string public constant Licensor = "LicensorCorp";
    string public constant Licensee = "LicenseeInc";
    bool public licensorSigned = false;
    bool public licenseeSigned = false;
    uint256 public signDate;
    uint256 public effectiveDate;
    uint256 public initialTerm = 10 * 365 days;
    uint256 public patentExpiryDate;
    uint256 public endDate;
    bool public controlChangeLicensor = false;
    bool public controlChangeLicensee = false;
    bool public terminationNotice = false;
    uint256 public terminationDate;
    bool public marketAuthorizationTransfer = false;
    uint256 public auditRequestedDate;
    bool public audited = false;
    string public breachDetails = "";
    uint256 public breachDate;
    bool public isTerminated = false;
    bool public allowSellRemain = true;
    string public breachParty;
    uint256 public terminationNoticeDate;

    // Royalties based on sales
    uint256 public constant LOW_RATE = 7;
    uint256 public constant MID_RATE = 8;
    uint256 public constant HIGH_RATE = 9;
    uint256 public constant TOP_RATE = 10;
    
    address payable public licensorAddress;

    constructor(address payable _licensor) {
        licensorAddress = _licensor;
        currentState = State.Draft;
    }

    modifier onlyInState(State _state) {
        require(currentState == _state, "Invalid state for this action.");
        _;
    }

    // Transition events
    event ContractSigned(string actor);
    event PatentExpirySet(uint256 expiryDate);
    event AgreementAutoTerminated(uint256 date);
    event ControlChanged(string party);
    event RoyaltyPaid(uint256 salesAmount, uint256 royaltyAmount);
    event TerminationNotified(uint256 date);
    event ContractTerminated(uint256 date);
    event RemainingStockAllowed(bool allowed);
    event MarketAuthorizationTransferred();
    event AuditRequested(uint256 date);
    event AuditCompleted();
    event ContractBreached(string breachType, string breachingParty, uint256 date);
    event BreachRemedied();
    event BreachUnremedied();
    
    // Functions for each event
    function signContract(string memory actor) public onlyInState(State.Draft) {
        if (keccak256(abi.encodePacked(actor)) == keccak256(abi.encodePacked(Licensor))) {
            licensorSigned = true;
        }
        if (keccak256(abi.encodePacked(actor)) == keccak256(abi.encodePacked(Licensee))) {
            licenseeSigned = true;
        }
        if (licensorSigned && licenseeSigned) {
            signDate = block.timestamp;
            effectiveDate = signDate;
            endDate = effectiveDate + initialTerm;
            currentState = State.Active;
            emit ContractSigned(actor);
        }
    }

    function setPatentExpiry(uint256 _patentExpiryDate) public onlyInState(State.Active) {
        require(msg.sender == licensorAddress, "Only Licensee can set patent expiry.");
        patentExpiryDate = _patentExpiryDate;
        if (patentExpiryDate > endDate) {
            endDate = patentExpiryDate;
        }
        emit PatentExpirySet(patentExpiryDate);
    }

    function autoTerminateAgreement() public onlyInState(State.Active) {
        require(block.timestamp > endDate, "Termination can only occur after endDate.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit AgreementAutoTerminated(terminationDate);
    }

    function changeOfControl(string memory controlChangeParty) public onlyInState(State.Active) {
        if (keccak256(abi.encodePacked(controlChangeParty)) == keccak256(abi.encodePacked(Licensor))) {
            controlChangeLicensor = true;
            // Licensee can decide to terminate afterward if needed
        } else if (keccak256(abi.encodePacked(controlChangeParty)) == keccak256(abi.encodePacked(Licensee))) {
            controlChangeLicensee = true;
            terminationDate = block.timestamp;
            isTerminated = true;
            currentState = State.Terminated;
        }
        emit ControlChanged(controlChangeParty);
    }

    function payRoyalty(uint256 annualNetSales) public payable onlyInState(State.Active) {
        require(msg.sender == licensorAddress, "Only Licensee can pay royalties.");
        uint256 royaltyRate;
        if (annualNetSales < 10 * 10**6) {
            royaltyRate = LOW_RATE;
        } else if (annualNetSales <= 20 * 10**6) {
            royaltyRate = MID_RATE;
        } else if (annualNetSales <= 30 * 10**6) {
            royaltyRate = HIGH_RATE;
        } else {
            royaltyRate = TOP_RATE;
        }
        uint256 royaltyAmount = (annualNetSales * royaltyRate) / 100;
        require(msg.value >= royaltyAmount, "Insufficient royalty payment.");
        licensorAddress.transfer(royaltyAmount);
        emit RoyaltyPaid(annualNetSales, royaltyAmount);
    }

    function notifyTermination() public onlyInState(State.Active) {
        require(block.timestamp < endDate, "Notification only before endDate.");
        terminationNoticeDate = block.timestamp;
        terminationNotice = true;
        emit TerminationNotified(terminationNoticeDate);
    }

    function terminateContract() public onlyInState(State.Active) {
        require(terminationNoticeDate != 0, "Termination notice required.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit ContractTerminated(terminationDate);
    }

    function sellRemainingStock() public onlyInState(State.Terminated) {
        if (block.timestamp <= terminationDate + 180 days) {
            allowSellRemain = true;
        } else if (block.timestamp > terminationDate + 180 days) {
            allowSellRemain = false;
        }
        emit RemainingStockAllowed(allowSellRemain);
    }

    function transferMarketAuthorization() public onlyInState(State.Terminated) {
        require(block.timestamp <= terminationDate + 90 days, "Authorization transfer allowed within 90 days after termination.");
        marketAuthorizationTransfer = true;
        emit MarketAuthorizationTransferred();
    }

    function requestAudit() public onlyInState(State.Active) {
        require(block.timestamp < endDate + 10 * 365 days, "Audit must be requested within 10 years of endDate.");
        auditRequestedDate = block.timestamp;
        emit AuditRequested(auditRequestedDate);
    }
    
    function completeAudit() public onlyInState(State.Active) {
        require(auditRequestedDate != 0, "Audit must be requested first.");
        audited = true;
        emit AuditCompleted();
    }

    function breachContract(string memory breachType) public onlyInState(State.Active) {
        breachDate = block.timestamp;
        breachParty = msg.sender == licensorAddress ? Licensor : Licensee;
        breachDetails = breachType;
        emit ContractBreached(breachType, breachParty, breachDate);
    }

    function remedyBreach() public {
        // Assuming the same condition for any state, typically would need more clarification
        require(msg.sender == licensorAddress || keccak256(abi.encodePacked(breachParty)) == keccak256(abi.encodePacked(Licensee)), "Only the breaching party can remedy.");
        require(block.timestamp <= breachDate + 60 days, "Remedy period expired.");
        breachDetails = "";
        breachParty = "";
        emit BreachRemedied();
    }

    function breachUnremedied() public onlyInState(State.Active) {
        require(block.timestamp > breachDate + 60 days, "60 days must have passed since breach.");
        require(bytes(breachDetails).length != 0, "Breach must be active.");
        isTerminated = true;
        currentState = State.Violated;
        emit BreachUnremedied();
    }

    // Fallback function
    receive() external payable {} // To accept ether directly
}
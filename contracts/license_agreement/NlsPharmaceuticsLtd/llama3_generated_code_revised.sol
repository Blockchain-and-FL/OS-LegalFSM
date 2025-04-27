pragma solidity ^0.8.0;

contract LicenseAgreement {
    enum State { draft, active, terminated, violated }
    State public currentState;

    address public licensorWallet;
    address public licenseeWallet;
    string public licensorName;
    string public licenseeName;
    bool public licensorSigned;
    bool public licenseeSigned;
    uint public signDate;
    uint public effectiveDate;
    uint public initialTerm;
    uint public patentExpiryDate;
    uint public endDate;
    uint public terminationDate;
    uint public terminationNoticeDate;
    uint public auditRequestedDate;
    uint public breachDate;
    bool public isTerminated;
    bool public allowSellRemain;
    bool public controlChangeLicensor;
    bool public controlChangeLicensee;
    bool public marketAuthorizationTransfer;
    bool public audited;
    string public breachDetails;
    address public breachParty;
    mapping (string => uint) public royaltyRates;

    event sign_contract(address indexed party);
    event set_patent_expiry(uint patentExpiryDate);
    event auto_terminate_agreement();
    event change_of_control(address indexed party);
    event pay_royalty(uint amount);
    event notify_termination();
    event terminate_contract();
    event sell_remaining_stock();
    event transfer_market_authorization();
    event request_audit();
    event complete_audit();
    event breach_contract(string breachType);
    event remedy_breach();
    event breach_unremedied();
    event StateTransition(State from, State to);

    constructor() {
        licensorName = "LicensorCorp";
        licenseeName = "LicenseeInc";
        initialTerm = 10 * 365 days;
        royaltyRates["<$10M"] = 7;
        royaltyRates["$10M-$20M"] = 8;
        royaltyRates["$20M-$30M"] = 9;
        royaltyRates[">$30M"] = 10;
    }

    function signContract() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == licensorWallet || msg.sender == licenseeWallet, "Unauthorized party.");
        if (msg.sender == licensorWallet) {
            licensorSigned = true;
        } else {
            licenseeSigned = true;
        }
        if (licensorSigned && licenseeSigned) {
            signDate = block.timestamp;
            effectiveDate = signDate;
            endDate = effectiveDate + initialTerm;
        }
        emit sign_contract(msg.sender);
        emit StateTransition(State.draft, State.active);
        currentState = State.active;
    }

    function setPatentExpiry(uint _patentExpiryDate) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == licenseeWallet, "Unauthorized party.");
        patentExpiryDate = _patentExpiryDate;
        endDate = max(endDate, patentExpiryDate);
        emit set_patent_expiry(patentExpiryDate);
    }

    function autoTerminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate, "Agreement not terminated.");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit auto_terminate_agreement();
        emit StateTransition(State.active, State.terminated);
        currentState = State.terminated;
    }

    function changeOfControl(address _controlChangeParty) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == licensorWallet || msg.sender == licenseeWallet, "Unauthorized party.");
        require(_controlChangeParty == licensorWallet || _controlChangeParty == licenseeWallet, "Invalid control change party.");
        if (_controlChangeParty == licensorWallet) {
            controlChangeLicensor = true;
            // Licensee has right to terminate
        } else {
            controlChangeLicensee = true;
            terminationDate = block.timestamp;
            isTerminated = true;
            emit terminate_contract();
            emit StateTransition(State.active, State.terminated);
            currentState = State.terminated;
        }
        emit change_of_control(_controlChangeParty);
    }

    function payRoyalty(uint _annualNetSales) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == licenseeWallet, "Unauthorized party.");
        uint royaltyAmount = calculateRoyalty(_annualNetSales);
        safeTransfer(payable(licensorWallet), royaltyAmount);
        emit pay_royalty(royaltyAmount);
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == licensorWallet || msg.sender == licenseeWallet, "Unauthorized party.");
        require(block.timestamp < endDate, "Termination notice not valid.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not sent.");
        terminationDate = block.timestamp;
        isTerminated = true;
        emit terminate_contract();
        emit StateTransition(State.active, State.terminated);
        currentState = State.terminated;
    }

    function sellRemainingStock() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == licenseeWallet, "Unauthorized party.");
        if (block.timestamp - terminationDate <= 6 * 30 days) {
            allowSellRemain = true;
        } else if (block.timestamp - terminationDate > 6 * 30 days) {
            allowSellRemain = false;
        }
        emit sell_remaining_stock();
    }

    function transferMarketAuthorization() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == licenseeWallet, "Unauthorized party.");
        require(block.timestamp - terminationDate <= 90 days, "Market authorization transfer not valid.");
        marketAuthorizationTransfer = true;
        emit transfer_market_authorization();
    }

    function requestAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == licensorWallet, "Unauthorized party.");
        require(block.timestamp < endDate + 10 * 365 days, "Audit request not valid.");
        auditRequestedDate = block.timestamp;
        emit request_audit();
    }

    function completeAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == licensorWallet, "Unauthorized party.");
        require(auditRequestedDate != 0, "Audit request not sent.");
        audited = true;
        emit complete_audit();
    }

    function breachContract(string memory _breachType) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == licensorWallet || msg.sender == licenseeWallet, "Unauthorized party.");
        breachDate = block.timestamp;
        breachParty = msg.sender;
        breachDetails = _breachType;
        emit breach_contract(_breachType);
    }

    function remedyBreach() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == breachParty, "Unauthorized party.");
        require(block.timestamp - breachDate <= 60 days, "Remedy breach not valid.");
        breachDetails = "";
        breachParty = address(0);
        emit remedy_breach();
    }

    function breachUnremedied() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp - breachDate > 60 days && bytes(breachDetails).length != 0, "Breach not unremedied.");
        isTerminated = true;
        emit breach_unremedied();
        emit StateTransition(State.active, State.violated);
        currentState = State.violated;
    }

    function calculateRoyalty(uint _annualNetSales) internal returns (uint) {
        // implement royalty calculation logic based on royaltyRates
    }

    function safeTransfer(address payable _recipient, uint _amount) internal {
        // implement safe transfer logic
    }

    function max(uint a, uint b) internal returns (uint) {
        return a > b ? a : b;
    }
}

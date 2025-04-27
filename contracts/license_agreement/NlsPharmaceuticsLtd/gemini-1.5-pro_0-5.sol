pragma solidity ^0.8.0;

contract LicensingAgreement {

    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }
    Party public Licensor;
    Party public Licensee;

    uint public signDate;
    uint public effectiveDate;
    uint public initialTerm = 10 * 365 days;
    uint public endDate;
    uint public patentExpiryDate;

    mapping(string => uint256) public royaltyRates; // Store royalty rates as basis points (e.g., 7% = 700)

    bool public controlChangeLicensor;
    bool public controlChangeLicensee;

    uint public terminationNoticeDate;
    uint public terminationDate;

    bool public marketAuthorizationTransfer;

    uint public auditRequestedDate;
    bool public audited;

    string public breachDetails;
    address public breachParty;
    uint public breachDate;

    bool public isTerminated;
    bool public allowSellRemain;


    constructor(address _licensorWallet, address _licenseeWallet) {
        Licensor.name = "LicensorCorp";
        Licensor.wallet = _licensorWallet;
        Licensee.name = "LicenseeInc";
        Licensee.wallet = _licenseeWallet;

        royaltyRates["<$10M"] = 700;
        royaltyRates["$10M-$20M"] = 800;
        royaltyRates["$20M-$30M"] = 900;
        royaltyRates[">$30M"] = 1000;

        currentState = State.draft;
    }


    event StateTransition(State from, State to);
    event sign_contract();
    event set_patent_expiry();
    event auto_terminate_agreement();
    event change_of_control();
    event pay_royalty();
    event notify_termination();
    event terminate_contract();
    event sell_remaining_stock();
    event transfer_market_authorization();
    event request_audit();
    event complete_audit();
    event breach_contract();
    event remedy_breach();
    event breach_unremedied();
    event make_payment();


    function signContract() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == Licensor.wallet || msg.sender == Licensee.wallet, "Unauthorized party.");

        if (msg.sender == Licensor.wallet) {
            Licensor.signed = true;
        } else {
            Licensee.signed = true;
        }

        if (Licensor.signed && Licensee.signed) {
            signDate = block.timestamp;
            effectiveDate = block.timestamp;
            endDate = effectiveDate + initialTerm;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_contract();
    }

    function setPatentExpiry(uint _patentExpiryDate) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == Licensee.wallet, "Unauthorized party.");

        patentExpiryDate = _patentExpiryDate;
        endDate = endDate > patentExpiryDate ? endDate : patentExpiryDate; //endDate = max(endDate, patentExpiryDate)

        emit set_patent_expiry();
    }

    function autoTerminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate, "Agreement cannot be terminated yet.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit auto_terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function changeOfControl(string memory _controlChangeParty) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == Licensor.wallet || msg.sender == Licensee.wallet, "Unauthorized party.");
        require(
            keccak256(bytes(_controlChangeParty)) == keccak256(bytes(Licensor.name)) || keccak256(bytes(_controlChangeParty)) == keccak256(bytes(Licensee.name)),
            "Invalid control change party"
        );

        if (keccak256(bytes(_controlChangeParty)) == keccak256(bytes(Licensor.name))) {
            controlChangeLicensor = true;
            // Licensee has right to terminate (handled separately by Licensee)
        } else {
            controlChangeLicensee = true;
            currentState = State.terminated;
            isTerminated = true;
            terminationDate = block.timestamp;
            emit StateTransition(State.active, State.terminated);
        }
        emit change_of_control();
    }



    function payRoyalty(uint256 _annualNetSales) public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == Licensee.wallet, "Unauthorized party.");

        uint256 royaltyRate;
        if (_annualNetSales < 10000000) { // Assuming $10M is represented as 10000000
            royaltyRate = royaltyRates["<$10M"];
        } else if (_annualNetSales < 20000000) {
            royaltyRate = royaltyRates["$10M-$20M"];
        } else if (_annualNetSales < 30000000) {
            royaltyRate = royaltyRates["$20M-$30M"];
        } else {
            royaltyRate = royaltyRates[">$30M"];
        }

        uint256 royaltyAmount = (_annualNetSales * royaltyRate) / 10000;
        safeTransfer(payable(Licensor.wallet), royaltyAmount); 

        emit pay_royalty();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == Licensor.wallet || msg.sender == Licensee.wallet, "Unauthorized party.");
        require(block.timestamp < endDate, "Cannot notify termination after endDate.");

        terminationNoticeDate = block.timestamp;

        emit notify_termination();
    }

    function terminateContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice has not been given.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_contract();
        emit StateTransition(State.active, State.terminated);
    }


    function sellRemainingStock() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == Licensee.wallet, "Unauthorized party.");

        if (block.timestamp <= terminationDate + 6 * 30 days) { // Assuming 30 days per month for simplicity
            allowSellRemain = true;
        } else {
            allowSellRemain = false;
        }
        emit sell_remaining_stock();
    }

    function transferMarketAuthorization() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == Licensee.wallet, "Unauthorized party.");
        require(block.timestamp <= terminationDate + 90 days, "Market authorization transfer window passed.");

        marketAuthorizationTransfer = true;
        emit transfer_market_authorization();
    }

    function requestAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == Licensor.wallet, "Unauthorized party.");
        require(block.timestamp <= endDate + 10 * 365 days, "Audit request window passed.");

        auditRequestedDate = block.timestamp;
        emit request_audit();
    }

    function completeAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == Licensor.wallet, "Unauthorized party.");
        require(auditRequestedDate != 0, "Audit has not been requested yet.");

        audited = true;
        emit complete_audit();
    }

    function breachContract(string calldata _breachType) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == Licensor.wallet || msg.sender == Licensee.wallet, "Unauthorized party.");

        breachDate = block.timestamp;
        breachParty = msg.sender;
        breachDetails = _breachType;
        emit breach_contract();
    }

    function remedyBreach() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == breachParty, "Only the breaching party can remedy the breach.");
        require(block.timestamp <= breachDate + 60 days, "Breach remedy window passed.");

        breachDetails = "";
        breachParty = address(0); // Reset breachParty
        emit remedy_breach();
    }

    function breachUnremedied() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > breachDate + 60 days && bytes(breachDetails).length != 0, "Breach can still be remedied.");

        isTerminated = true;
        currentState = State.violated;
        emit breach_unremedied();
        emit StateTransition(State.active, State.violated);
    }


    // Helper function for safe transfers
    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}
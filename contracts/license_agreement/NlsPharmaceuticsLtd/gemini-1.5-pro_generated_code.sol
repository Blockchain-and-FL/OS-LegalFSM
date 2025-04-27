pragma solidity ^0.8.0;

contract LicensingAgreement {

    enum State { draft, active, terminated, violated }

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

    mapping(string => uint) public royaltyRates; // Example: ">$30M": 10% will be stored as ">$30M": 10 (representing 10/100)

    bool public controlChangeLicensor;
    bool public controlChangeLicensee;
    uint public terminationNoticeDate;  // Renamed for clarity
    uint public terminationDate;
    bool public marketAuthorizationTransfer;
    uint public auditRequestedDate;
    bool public audited;
    string public breachDetails;
    uint public breachDate;
    address public breachParty; // Store the address of the breaching party
    bool public isTerminated;
    bool public allowSellRemain;

    State public currentState;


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
    event make_payment(); // From the example

    constructor(address _licensorWallet, address _licenseeWallet) {
        Licensor.name = "LicensorCorp";
        Licensor.wallet = _licensorWallet;
        Licensee.name = "LicenseeInc";
        Licensee.wallet = _licenseeWallet;
        currentState = State.draft;   // Initial state
        royaltyRates["<$10M"] = 7;
        royaltyRates["$10M-$20M"] = 8;
        royaltyRates["$20M-$30M"] = 9;
        royaltyRates[">$30M"] = 10;

    }


    function safeTransfer(address payable _to, uint256 _amount) internal  {
       (bool success, ) = _to.call{value: _amount}("");

         // Check if the transfer succeeded 
        require(success,  "Transfer failed.");       
    }



    function signContract() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == Licensor.wallet) {
            Licensor.signed = true;
        } else if (msg.sender == Licensee.wallet) {
            Licensee.signed = true;
        } else {
            revert("Unauthorized party.");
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
        endDate = endDate > patentExpiryDate ? endDate : patentExpiryDate;  //max(endDate, patentExpiryDate)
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

        if (keccak256(bytes(_controlChangeParty)) == keccak256(bytes(Licensor.name))) {
            controlChangeLicensor = true;
            // Licensee has the right to terminate (but it's not automatic)
        } else if (keccak256(bytes(_controlChangeParty)) == keccak256(bytes(Licensee.name))) {
            controlChangeLicensee = true;
            currentState = State.terminated;
            isTerminated = true;
            terminationDate = block.timestamp;
            emit StateTransition(State.active, State.terminated);

        } else {
            revert("Invalid control change party.");
        }
      emit change_of_control();
    }


    function payRoyalty(uint _annualNetSales) public payable {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == Licensee.wallet, "Unauthorized party.");

        uint royaltyRate;
        if (_annualNetSales < 10000000) { // Assuming $10M == 10,000,000 units of currency
           royaltyRate = royaltyRates["<$10M"]; 
        } else if (_annualNetSales < 20000000) {
            royaltyRate = royaltyRates["$10M-$20M"];
        } else if (_annualNetSales < 30000000) {
            royaltyRate = royaltyRates["$20M-$30M"];
        } else {
            royaltyRate = royaltyRates[">$30M"];
        }

        uint royaltyAmount = (_annualNetSales * royaltyRate) / 100;
         safeTransfer(payable(Licensor.wallet), royaltyAmount);

        emit pay_royalty();
    }


    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate, "Too late to notify.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice required first.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_contract();
        emit StateTransition(State.active, State.terminated);
    }


    function sellRemainingStock() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == Licensee.wallet, "Unauthorized party.");
        if (block.timestamp <= terminationDate + (6 * 30 days) ) {  // Approx. 6 months
            allowSellRemain = true;
        } else {
            allowSellRemain = false;
        }
       emit sell_remaining_stock();
    }

    function transferMarketAuthorization() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == Licensee.wallet, "Unauthorized party.");
        require(block.timestamp <= terminationDate + 90 days, "Too late to transfer market authorization.");
        marketAuthorizationTransfer = true;
        emit transfer_market_authorization();
    }

    function requestAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == Licensor.wallet, "Unauthorized party.");
        require(block.timestamp <= endDate + (10 * 365 days) , "Too late to request audit.");

        auditRequestedDate = block.timestamp;
       emit request_audit();
    }



    function completeAudit() public {
       require(currentState == State.active, "Invalid state transition.");
       require(msg.sender == Licensor.wallet, "Unauthorized party.");
        require(auditRequestedDate != 0, "Audit has not been requested.");
        audited = true;
        emit complete_audit();

    }


    function breachContract(string calldata _breachType) public {
        require(currentState == State.active, "Invalid state transition.");

        breachDate = block.timestamp;
        breachParty = msg.sender; // Record the address of the breaching party
        breachDetails = _breachType;
        emit breach_contract();

    }

    function remedyBreach() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == breachParty, "Only breaching party can remedy.");
        require(block.timestamp <= breachDate + 60 days, "Too late to remedy breach.");
        breachDetails = ""; // Clear breach details
        breachParty = address(0); // Reset the breaching party
        emit remedy_breach();
    }


    function breachUnremedied() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > breachDate + 60 days && bytes(breachDetails).length > 0, "Breach can still be remedied or has been remedied.");

        currentState = State.violated;
        isTerminated = true; // Contract is considered terminated in violated state
        emit breach_unremedied();
        emit StateTransition(State.active, State.violated);

    }


}
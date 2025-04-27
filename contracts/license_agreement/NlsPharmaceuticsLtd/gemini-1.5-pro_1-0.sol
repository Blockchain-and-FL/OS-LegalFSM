pragma solidity ^0.8.0;

enum State { draft, active, terminated, violated }

contract LicensingAgreement {

    address payable public Licensor;
    address payable public Licensee;
    string public LicensorName;
    string public LicenseeName;
    bool public LicensorSigned;
    bool public LicenseeSigned;
    uint256 public signDate;
    uint256 public effectiveDate;
    uint256 public initialTerm;
    uint256 public endDate;
    uint256 public patentExpiryDate;

    // Royalty rates as basis points (e.g., 7% = 700)
    mapping(uint256 => uint256) public royaltyRates;

    bool public controlChangeLicensor;
    bool public controlChangeLicensee;
    bool public terminationNotice;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public marketAuthorizationTransfer;
    uint256 public auditRequestedDate;
    bool public audited;
    string public breachDetails;
    uint256 public breachDate;
    address public breachParty;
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
    event make_payment();


    constructor(address payable _licensor, address payable _licensee) {
        Licensor = _licensor;
        Licensee = _licensee;
        LicensorName = "LicensorCorp";
        LicenseeName = "LicenseeInc";
        initialTerm = 10 * 365 days;
        royaltyRates[10000000] = 700;  // <$10M: 7%
        royaltyRates[20000000] = 800;  // $10M-$20M: 8%
        royaltyRates[30000000] = 900;  // $20M-$30M: 9%
        royaltyRates[40000000] = 1000; // >$30M: 10% (Example value, adjust as needed)

        currentState = State.draft;
         allowSellRemain = true;
    }

    function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed");
    }


 function signContract() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == Licensor || msg.sender == Licensee, "Unauthorized party.");

        if (msg.sender == Licensor) {
            LicensorSigned = true;
        } else if (msg.sender == Licensee) {
            LicenseeSigned = true;
        }

        if (LicensorSigned && LicenseeSigned) {
            signDate = block.timestamp;
            effectiveDate = signDate;
            endDate = effectiveDate + initialTerm;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_contract();
    }

    function setPatentExpiry(uint256 _patentExpiryDate) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == Licensee, "Unauthorized party.");
        patentExpiryDate = _patentExpiryDate;
        endDate = _patentExpiryDate > endDate? _patentExpiryDate : endDate; //max(endDate, _patentExpiryDate);
        emit set_patent_expiry();    
    }

    function autoTerminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > endDate, "Agreement not yet expired.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit auto_terminate_agreement();
        emit StateTransition(State.active, State.terminated);

    }

    function changeOfControl(string memory _controlChangeParty) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == Licensor || msg.sender == Licensee, "Unauthorized party.");

         bytes32 controlChangePartyHash = keccak256(bytes(_controlChangeParty));
        bytes32 LicensorHash = keccak256(bytes(LicensorName));
        bytes32 LicenseeHash =  keccak256(bytes(LicenseeName));


        if (controlChangePartyHash == LicensorHash) {
            controlChangeLicensor = true;
            // Licensee has right to terminate (handled separately)
        } else if (controlChangePartyHash == LicenseeHash) {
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
        require(msg.sender == Licensee, "Unauthorized party.");

        uint256 royaltyRate = 0;
        if (_annualNetSales < 10000000) {
            royaltyRate = royaltyRates[10000000];
        } else if (_annualNetSales < 20000000) {
            royaltyRate = royaltyRates[20000000];
        } else if (_annualNetSales < 30000000) {
            royaltyRate = royaltyRates[30000000];
        } else {
            royaltyRate = royaltyRates[40000000];
        }

        uint256 royaltyAmount = (_annualNetSales * royaltyRate) / 10000;
        safeTransfer(Licensor, royaltyAmount);
        emit pay_royalty();

    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == Licensor || msg.sender == Licensee, "Unauthorized party.");
        require(block.timestamp < endDate, "Cannot terminate after end date.");
         terminationNoticeDate = block.timestamp;

        emit notify_termination();
    }


    function terminateContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not given.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
         emit StateTransition(State.active, State.terminated);

        emit terminate_contract();

    }

    function sellRemainingStock() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == Licensee, "Unauthorized party.");

        if (block.timestamp <= terminationDate + 182 days) { //6 months after
            allowSellRemain = true;
        }
        if(block.timestamp > terminationDate + 182 days){ //after 6months
             allowSellRemain = false;

        }
        emit sell_remaining_stock();

    }

    function transferMarketAuthorization() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == Licensee, "Unauthorized party.");
        require(block.timestamp <= terminationDate + 90 days, "Transfer period expired.");

        marketAuthorizationTransfer = true;
         emit transfer_market_authorization();


    }


    function requestAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == Licensor, "Unauthorized party.");
        require(block.timestamp < endDate + (10 * 365 days) , "Audit request period expired.");

        auditRequestedDate = block.timestamp;
        emit request_audit();

    }


    function completeAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == Licensor, "Unauthorized party.");
        require(auditRequestedDate != 0, "Audit was not requested.");

        audited = true;
        emit complete_audit();
    }


    function breachContract(string calldata _breachType) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == Licensor || msg.sender == Licensee, "Unauthorized party.");
        breachDate = block.timestamp;
        breachParty = msg.sender;
        breachDetails = _breachType;
         emit breach_contract();

    }

    function remedyBreach() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == breachParty, "Unauthorized party.");
        require(block.timestamp <= breachDate + 60 days, "Remedy period expired.");

        breachDetails = "";
        breachParty = address(0);
        emit remedy_breach();

    }

    function breachUnremedied() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > breachDate + 60 days, "Remedy period not expired.");
        require(bytes(breachDetails).length >0, "Breach already remedied.");

         isTerminated = true;
         currentState = State.violated;
         emit StateTransition(State.active, State.violated);

        emit breach_unremedied();

    }



}
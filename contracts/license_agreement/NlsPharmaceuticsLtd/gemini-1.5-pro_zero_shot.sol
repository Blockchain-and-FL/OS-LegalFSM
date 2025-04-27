pragma solidity ^0.8.0;

contract LicensingAgreement {

    struct RoyaltyRate {
        uint256 threshold;
        uint256 percentage;
    }

    string public Licensor_name;
    string public Licensee_name;
    bool public Licensor_signed;
    bool public Licensee_signed;
    uint256 public signDate;
    uint256 public effectiveDate;
    uint256 public initialTerm = 10 * 365 days;
    uint256 public patentExpiryDate;
    uint256 public endDate;
    RoyaltyRate[] public royaltyRates;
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
    string public breachParty;
    bool public isTerminated;
    bool public allowSellRemain;
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;


    constructor() {
        Licensor_name = "LicensorCorp";
        Licensee_name = "LicenseeInc";
        currentState = State.Draft;
        allowSellRemain = true;
        // Initialize royalty rates
        royaltyRates.push(RoyaltyRate(10000000, 7)); // <$10M: 7% (assuming 1 token = $1)
        royaltyRates.push(RoyaltyRate(20000000, 8)); // $10M-$20M: 8%
        royaltyRates.push(RoyaltyRate(30000000, 9)); // $20M-$30M: 9%
        royaltyRates.push(RoyaltyRate(2**256 - 1, 10)); // >$30M: 10%
    }

    event ContractSigned(uint256 signDate);
    event PatentExpirySet(uint256 patentExpiryDate);
    event AgreementTerminated(uint256 terminationDate);
    event ControlChanged(string party);
    event RoyaltyPaid(uint256 amount);
    event TerminationNotified(uint256 terminationNoticeDate);
    event ContractTerminated(uint256 terminationDate);
    event RemainingStockSold();
    event MarketAuthorizationTransferred();
    event AuditRequested(uint256 auditRequestedDate);
    event AuditCompleted();
    event ContractBreached(string breachType, string breachParty, uint256 breachDate);
    event BreachRemedied();

    modifier onlyParty() {
        require(msg.sender == payable(address(this)), "Only parties can call this function."); // Placeholder for party identification
        _;
    }


    function sign_contract() external onlyParty {
        require(currentState == State.Draft, "Contract is not in Draft state");

        if (msg.sender == payable(address(this)) ) { Licensor_signed = true;}
        if (msg.sender == payable(address(this))) { Licensee_signed = true; }

        if (Licensor_signed && Licensee_signed) {
            signDate = block.timestamp;
            effectiveDate = block.timestamp;
            endDate = effectiveDate + initialTerm;
            currentState = State.Active;
            emit ContractSigned(signDate);
        }
    }


    function set_patent_expiry(uint256 _patentExpiryDate) external onlyParty{
        require(currentState == State.Active, "Contract is not in Active state.");

        patentExpiryDate = _patentExpiryDate;
        endDate = _patentExpiryDate > endDate ? _patentExpiryDate : endDate;
        emit PatentExpirySet(_patentExpiryDate);

    }



    function auto_terminate_agreement() external onlyParty {
        require(currentState == State.Active, "Contract is not in Active state.");
        require(block.timestamp > endDate, "Contract end date not reached.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit AgreementTerminated(terminationDate);
    }

    function change_of_control(string memory _controlChangeParty) external onlyParty {
        require(currentState == State.Active, "Contract is not in Active state.");
        require(
            keccak256(bytes(_controlChangeParty)) == keccak256(bytes(Licensor_name)) ||
            keccak256(bytes(_controlChangeParty)) == keccak256(bytes(Licensee_name)),
            "Invalid control change party."
        );

        if (keccak256(bytes(_controlChangeParty)) == keccak256(bytes(Licensor_name))) {
            controlChangeLicensor = true;
            // Licensee has right to terminate (off-chain action)
         } else if (keccak256(bytes(_controlChangeParty)) == keccak256(bytes(Licensee_name))) {
             controlChangeLicensee = true;
             currentState = State.Terminated;
             isTerminated = true;
             terminationDate = block.timestamp;
             emit AgreementTerminated(terminationDate);
             emit ControlChanged(Licensee_name);
         }


    }

    function pay_royalty(uint256 _annualNetSales) external onlyParty {
        require(currentState == State.Active, "Contract is not in Active state.");

        uint256 royaltyPercentage = 0;
        for (uint256 i = 0; i < royaltyRates.length; i++) {
            if (_annualNetSales < royaltyRates[i].threshold) {
                royaltyPercentage = royaltyRates[i].percentage;
                break;
            }
        }


        uint256 royaltyAmount = (_annualNetSales * royaltyPercentage) / 100;
         // Placeholder for royalty transfer
        emit RoyaltyPaid(royaltyAmount);


    }

    function notify_termination() external onlyParty {

       require(currentState == State.Active, "Contract is not in Active state");
       require(block.timestamp < endDate, "Contract already ended");

        terminationNoticeDate = block.timestamp;
        terminationNotice = true;
        emit TerminationNotified(terminationNoticeDate);
    }

    function terminate_contract() external onlyParty {

        require(currentState == State.Active, "Contract not in Active state");
        require(terminationNoticeDate != 0, "No termination notice has been issued.");

        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit ContractTerminated(terminationDate);

    }

    function sell_remaining_stock() external onlyParty {

       require(currentState == State.Terminated, "Contract is not in Terminated state.");


        if (block.timestamp <= terminationDate + 6 months) {  // placeholder for months calculation
            allowSellRemain = true;

        }


        if (block.timestamp > terminationDate + 6 months) {
            allowSellRemain = false;
        }
          emit RemainingStockSold();
    }

    function transfer_market_authorization() external onlyParty {

        require(currentState == State.Terminated, "Contract is not in Terminated state.");
        require(block.timestamp <= terminationDate + 90 days, "Market authorization transfer window has passed.");

        marketAuthorizationTransfer = true;

           emit MarketAuthorizationTransferred();
 }


    function request_audit() external onlyParty {
        require(currentState == State.Active, "Contract is not in Active state.");

        require(block.timestamp < endDate + 10 * 365 days, "Too late to request an audit.");
        auditRequestedDate = block.timestamp;
        emit AuditRequested(auditRequestedDate);
    }

    function complete_audit() external onlyParty {
        require(currentState == State.Active, "Contract is not in Active state.");
        require(auditRequestedDate != 0, "No audit has been requested.");

        audited = true;

       emit AuditCompleted();
    }

    function breach_contract(string calldata _breachType) external onlyParty {
        require(currentState == State.Active, "Contract is not in Active state.");

        breachDate = block.timestamp;

        if(msg.sender == payable(address(this)) ){breachParty = Licensor_name;}

         if(msg.sender == payable(address(this)) ){breachParty = Licensee_name;}

        breachDetails = _breachType;
       emit ContractBreached(_breachType, breachParty, breachDate);
    }

    function remedy_breach() external onlyParty {
        require(currentState == State.Active, "Contract is not in Active state.");

          require(msg.sender == payable(address(this)) && keccak256(bytes(breachParty)) == keccak256(bytes(Licensor_name)) || msg.sender == payable(address(this)) && keccak256(bytes(breachParty)) == keccak256(bytes(Licensee_name)), "Only the breaching party can remedy the breach." );
          require(block.timestamp <= breachDate + 60 days, "Breach remedy period has expired.");


        breachDetails = "";
        breachParty = "";

         emit BreachRemedied();
    }

    function breach_unremedied() external onlyParty {
        require(currentState == State.Active, "Contract is not in Active state.");
        require(block.timestamp > breachDate + 60 days && bytes(breachDetails).length != 0, "Breach can still be remedied or has already been remedied.");



        currentState = State.Violated;
        isTerminated = true;

    }
}
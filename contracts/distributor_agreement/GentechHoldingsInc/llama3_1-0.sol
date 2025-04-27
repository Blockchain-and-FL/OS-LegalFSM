pragma solidity ^0.8.0;

contract Agreement {
    // State definitions
    enum State { draft, active, expired, terminated, violated, completed }

    // State variables
    State public currentState;
    bool public partyASigned;
    bool public partyBSigned;
    uint public executionDate;
    uint public endDate;
    uint public nextPriceIncreaseDate;
    uint public terminationDate;
    uint public renewNoticeDate;
    bool public isRenewed;
    uint public receiveProductDate;
    bool public defectiveReported;
    uint public terminationNoticeDate;
    uint public violatedDate;

    // Party information
    address public partyA;
    address public partyB;

    // Other variables
    uint[] public priceEachYear;
    uint public firstYearPrice;
    uint public price;
    bool public exclusiveDistribution;
    uint public productDefectNoticePeriod;
    string public intellectualPropertyRights;

    // Events
    event sign_agreement(address signer);
    event check_agreement_expiration();
    event renew_notice();
    event first_year_price(uint price);
    event request_price_adjustment(uint price);
    event breach_exclusive_distribution();
    event receive_products();
    event report_defective_products();
    event process_defective_products();
    event dispute_intellectual_property();
    event provide_termination_notice();
    event terminate_agreement();
    event StateTransition(State from, State to);

    // Modifiers
    modifier onlyPartyA {
        require(msg.sender == partyA, "Unauthorized party.");
        _;
    }

    modifier onlyPartyB {
        require(msg.sender == partyB, "Unauthorized party.");
        _;
    }

    modifier onlyEitherParty {
        require(msg.sender == partyA || msg.sender == partyB, "Unauthorized party.");
        _;
    }

    // Function to initialize the contract
    constructor (
        address _partyA,
        address _partyB
    ) public {
        partyA = _partyA;
        partyB = _partyB;
        currentState = State.draft;
    }

    // Function to sign the agreement
    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            endDate = executionDate + 3 * 365 days;
            nextPriceIncreaseDate = executionDate + 365 days;
            currentState = State.active;
        }
        emit sign_agreement(msg.sender);
        emit StateTransition(State.draft, State.active);
    }

    // Function to check agreement expiration
    function checkAgreementExpiration() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= executionDate + 3 * 365 days && !isRenewed, "Agreement has not expired.");
        terminationDate = block.timestamp;
        currentState = State.expired;
        emit check_agreement_expiration();
        emit StateTransition(State.active, State.expired);
    }

    // Function to send renew notice
    function renewNotice() public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= endDate - 90 days, "Renew notice period has passed.");
        renewNoticeDate = block.timestamp;
        endDate += 3 * 365 days;
        isRenewed = true;
        emit renew_notice();
    }

    // Function to set first year price
    function setFirstYearPrice(uint _price) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= executionDate + 365 days && priceEachYear.length == 0, "First year price already set.");
        priceEachYear.push(_price);
        emit first_year_price(_price);
    }

    // Function to request price adjustment
    function requestPriceAdjustment(uint _price) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp <= nextPriceIncreaseDate - 90 days, "Price adjustment notice period has passed.");
        require((priceEachYear.length == 0 || (_price - priceEachYear[priceEachYear.length - 1]) / priceEachYear[priceEachYear.length - 1] <= 5 / 100), "Price increase exceeds limit.");
        nextPriceIncreaseDate += 365 days;
        priceEachYear.push(_price);
        emit request_price_adjustment(_price);
    }

    // Function to breach exclusive distribution
    function breachExclusiveDistribution(bool _exclusiveDistribution) public onlyPartyA {
        require(currentState == State.active, "Invalid state transition.");
        require(!_exclusiveDistribution, "Exclusive distribution is not breached.");
        violatedDate = block.timestamp;
        currentState = State.violated;
        emit breach_exclusive_distribution();
        emit StateTransition(State.active, State.violated);
    }

    // Function to receive products
    function receiveProducts() public onlyPartyB {
        receiveProductDate = block.timestamp;
        emit receive_products();
    }

    // Function to report defective products
    function reportDefectiveProducts() public onlyPartyB {
        require(block.timestamp <= receiveProductDate + 7 days, "Product defect notice period has passed.");
        defectiveReported = true;
        receiveProductDate = 0;
        emit report_defective_products();
    }

    // Function to process defective products
    function processDefectiveProducts() public onlyPartyA {
        require(defectiveReported, "No defective products reported.");
        defectiveReported = false;
        emit process_defective_products();
    }

    // Function to dispute intellectual property
    function disputeIntellectualProperty(string memory _intellectualPropertyRights) public onlyPartyB {
        require(currentState == State.active, "Invalid state transition.");
        require(!_isEqual(_intellectualPropertyRights, intellectualPropertyRights), "Intellectual property rights are not disputed.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit dispute_intellectual_property();
        emit StateTransition(State.active, State.terminated);
    }

    // Function to provide termination notice
    function provideTerminationNotice() public onlyEitherParty {
        terminationNoticeDate = block.timestamp;
        emit provide_termination_notice();
    }

    // Function to terminate agreement
    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= terminationNoticeDate + 90 days, "Termination notice period has not passed.");
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    // Helper function to check if two strings are equal
    function _isEqual(string memory _a, string memory _b) internal pure returns (bool) {
        return keccak256(abi.encodePacked(_a)) == keccak256(abi.encodePacked(_b));
    }
}

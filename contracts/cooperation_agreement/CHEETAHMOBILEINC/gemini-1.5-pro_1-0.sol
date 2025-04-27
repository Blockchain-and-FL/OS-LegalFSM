pragma solidity ^0.8.0;

contract Agreement {

    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        bool signed;
        address payable wallet;
        uint256 revenueShare;
        bool breach; // Added for breach tracking
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    bool public isRenewed;
    uint256 public renewPeriod = 12 * 30 days;
    uint256 public terminationNoticePeriod = 30 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public defaultTraffic;
    uint256 public nonDefaultTraffic;
    uint256 public revenueShareDefault;
    uint256 public revenueShareNonDefault;
    bool public isTerminated;
    bool public isViolated;
    string public violationDetails;
    uint256 public violationDate;
    uint256 public threshold = 50000;


    event StateTransition(State fromState, State toState);
    event sign_agreement();
    event renew_decision();
    event breach_contract_notice();
    event breach_contract();
    event revenue_share_calculation();
    event misuse_information();
    event transfer_violation();
    event make_payment(); // Placeholder event

    constructor(address payable _partyAWallet, address payable _partyBWallet) {
        partyA.name = "Beike Internet Security Technology Co., Ltd.";
        partyB.name = "Baidu Online Network Technology (Beijing) Co., Ltd.";
        partyA.wallet = _partyAWallet;
        partyB.wallet = _partyBWallet;
        endDate = block.timestamp + 730 days; //  "2015-04-30" approximately 2 years from now. Adjust as needed.
        currentState = State.draft;
    }


    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        } else {
            revert("Unauthorized party.");
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();

    }

    function renewDecision(bool both_renew_decision) public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate - 30 days, "Renewal period passed.");
        require(!isTerminated, "Contract already terminated.");

        if (msg.sender == partyA.wallet || msg.sender == partyB.wallet){ // Either party can trigger
            if (both_renew_decision) {
                isRenewed = true;
                endDate = endDate + renewPeriod;
            } else {
                currentState = State.terminated;
                terminationDate = block.timestamp;
                isTerminated = true;
                emit StateTransition(State.active, State.terminated);
            }
        } else { revert("Invalid party"); }
        emit renew_decision();
    }

    function breachContractNotice(uint256 revenueShare) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");

        partyA.revenueShare = revenueShare;
        partyB.breach = true;
        isViolated = true; 
        emit breach_contract_notice();
    }

    function breachContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(partyB.breach, "No breach recorded.");

        violationDate = block.timestamp;
        isViolated = true;
        safeTransfer(partyA.wallet, partyA.revenueShare * 30 / 100);
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit breach_contract();
    }

    function revenueShareCalculation(uint256 _defaultTraffic, uint256 _nonDefaultTraffic) public {
        require(currentState == State.active, "Invalid state transition.");

        defaultTraffic = _defaultTraffic;
        nonDefaultTraffic = _nonDefaultTraffic;

        if (defaultTraffic < threshold) {
            revenueShareDefault = 5; // Representing 5%
            revenueShareNonDefault = 8; // Representing 8%
        } else {
            revenueShareDefault = 10; // Representing 10%
            revenueShareNonDefault = 16;  // Representing 16%
        }
        emit revenue_share_calculation();
    }

    function misuseInformation(bool commercialUse) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(commercialUse, "Commercial use not confirmed.");

        violationDate = block.timestamp;
        violationDetails = "Commercial use of Party B's information";
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit misuse_information();
    }


    function transferViolation(bool thirdPartyTransfer) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(thirdPartyTransfer, "Third-party transfer not confirmed.");

        violationDate = block.timestamp;
        violationDetails = "Transfer of rights to third party";
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit transfer_violation();
    }



    // Helper function for safe transfer
     function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed");
    }
}
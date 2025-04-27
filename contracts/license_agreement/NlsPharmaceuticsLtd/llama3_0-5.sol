pragma solidity ^0.8.0;

contract LicenseAgreement {
    enum State { draft, active, terminated, violated }

    address private licensorWallet;
    address private licenseeWallet;

    string private licensorName;
    string private licenseeName;

    bool private licensorSigned;
    bool private licenseeSigned;

    uint private signDate;
    uint private effectiveDate;
    uint private endDate;
    uint private patentExpiryDate;
    uint private terminationDate;
    uint private terminationNoticeDate;
    uint private auditRequestedDate;
    uint private breachDate;

    bool private controlChangeLicensor;
    bool private controlChangeLicensee;
    bool private terminationNotice;
    bool private marketAuthorizationTransfer;
    bool private audited;
    bool private isTerminated;
    bool private allowSellRemain;

    string private breachDetails;
    address private breachParty;

    mapping (string => uint) private royaltyRates;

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
        auditRequestedDate = 0;
        breachDate = 0;
        controlChangeLicensor = false;
        controlChangeLicensee = false;
        terminationNotice = false;
        marketAuthorizationTransfer = false;
        audited = false;
        isTerminated = false;
        allowSellRemain = true;
        breachDetails = "";
        breachParty = address(0);

        royaltyRates["<$10M"] = 7;
        royaltyRates["$10M-$20M"] = 8;
        royaltyRates["$20M-$30M"] = 9;
        royaltyRates[">$30M"] = 10;

        currentState = State.draft;
    }

    function signContract(address actor) public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == actor, "Unauthorized party.");
        if (actor == licensorWallet) {
            licensorSigned = true;
        } else if (actor == licenseeWallet) {
            licenseeSigned = true;
        }
        if (licensorSigned && licenseeSigned) {
            signDate = block.timestamp;
            effectiveDate = signDate;
            endDate = effectiveDate + 10 * 365 days;
            currentState = State.active;
            emit sign_contract();
            emit StateTransition(State.draft, State.active);
        }
    }

    function setPatentExpiry(uint patentExpiryDate_) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == licenseeWallet, "Unauthorized party.");
        patentExpiryDate = patentExpiryDate_;
        endDate = max(endDate, patentExpiryDate_);
        emit set_patent_expiry();
    }

    function autoTerminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= endDate, "Agreement not terminated.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit auto_terminate_agreement();
        emit StateTransition(State.active, State.terminated);
    }

    function changeOfControl(address controlChangeParty) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == controlChangeParty, "Unauthorized party.");
        if (controlChangeParty == licensorWallet) {
            controlChangeLicensor = true;
            // Licensee has right to terminate
        } else if (controlChangeParty == licenseeWallet) {
            controlChangeLicensee = true;
            currentState = State.terminated;
            isTerminated = true;
            terminationDate = block.timestamp;
            emit change_of_control();
            emit StateTransition(State.active, State.terminated);
        }
    }

    function payRoyalty(uint annualNetSales) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == licenseeWallet, "Unauthorized party.");
        uint royalty = calculateRoyalty(annualNetSales);
        safeTransfer(payable(licensorWallet), royalty);
        emit pay_royalty();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < endDate, "Termination notice invalid.");
        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(terminationNoticeDate != 0, "Termination notice not sent.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit terminate_contract();
        emit StateTransition(State.active, State.terminated);
    }

    function sellRemainingStock() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == licenseeWallet, "Unauthorized party.");
        if (block.timestamp <= terminationDate + 6 months) {
            allowSellRemain = true;
        } else if (block.timestamp > terminationDate + 6 months) {
            allowSellRemain = false;
        }
        emit sell_remaining_stock();
    }

    function transferMarketAuthorization() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == licenseeWallet, "Unauthorized party.");
        require(block.timestamp <= terminationDate + 90 days, "Market authorization transfer invalid.");
        marketAuthorizationTransfer = true;
        emit transfer_market_authorization();
    }

    function requestAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == licensorWallet, "Unauthorized party.");
        require(block.timestamp < endDate + 10 years, "Audit request invalid.");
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

    function breachContract(string memory breachType) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender != address(0), "Unauthorized party.");
        breachDate = block.timestamp;
        breachParty = msg.sender;
        breachDetails = breachType;
        emit breach_contract();
    }

    function remedyBreach() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == breachParty, "Unauthorized party.");
        require(block.timestamp <= breachDate + 60 days, "Remedy breach invalid.");
        breachDetails = "";
        breachParty = address(0);
        emit remedy_breach();
    }

    function breachUnremedied() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp > breachDate + 60 days && breachDetails != "", "Breach unremedied invalid.");
        isTerminated = true;
        currentState = State.violated;
        emit breach_unremedied();
        emit StateTransition(State.active, State.violated);
    }

    function calculateRoyalty(uint annualNetSales) internal returns (uint) {
        // Implement royalty calculation logic based on royaltyRates
    }

    function safeTransfer(address payable recipient, uint amount) internal {
        // Implement safe transfer logic
    }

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
    event StateTransition(State, State);
}

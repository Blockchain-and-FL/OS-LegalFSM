// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract LicenseAgreement {
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public Licensor;
    Party public Licensee;

    uint256 public signDate;
    uint256 public effectiveDate;
    uint256 public initialTerm = 10 * 365 days; // 10 years
    uint256 public patentExpiryDate;
    uint256 public endDate;
    uint8[] royaltyRates = [7, 8, 9, 10];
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

    address public breachParty;
    uint256 public terminationNoticeDate;

    event StateTransition(State from, State to);
    event SignContract();
    event SetPatentExpiry();
    event AutoTerminateAgreement();
    event ChangeOfControl();
    event PayRoyalty();
    event NotifyTermination();
    event TerminateContract();
    event SellRemainingStock();
    event TransferMarketAuthorization();
    event RequestAudit();
    event CompleteAudit();
    event BreachContract();
    event RemedyBreach();
    event BreachUnremedied();

    constructor(address licensorWallet, address licenseeWallet) {
        Licensor = Party("LicensorCorp", licensorWallet, false);
        Licensee = Party("LicenseeInc", licenseeWallet, false);
        currentState = State.Draft;
    }

    modifier onlyInState(State requiredState) {
        require(currentState == requiredState, "Invalid state transition.");
        _;
    }

    modifier onlyParty(Party memory _party) {
        require(msg.sender == _party.wallet, "Unauthorized party.");
        _;
    }

    function signContract() public onlyInState(State.Draft) {
        if (msg.sender == Licensor.wallet) {
            Licensor.signed = true;
        }
        if (msg.sender == Licensee.wallet) {
            Licensee.signed = true;
        }

        emit SignContract();

        if (Licensor.signed && Licensee.signed) {
            signDate = block.timestamp;
            effectiveDate = signDate;
            endDate = effectiveDate + initialTerm;
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
    }

    function setPatentExpiry(uint256 _patentExpiryDate) public onlyInState(State.Active) onlyParty(Licensee) {
        patentExpiryDate = _patentExpiryDate;
        endDate = endDate > patentExpiryDate ? endDate : patentExpiryDate;

        emit SetPatentExpiry();
    }

    function autoTerminateAgreement() public onlyInState(State.Active) {
        require(block.timestamp > endDate, "Agreement has not ended yet.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;

        emit AutoTerminateAgreement();
        emit StateTransition(State.Active, State.Terminated);
    }

    function changeOfControl(string memory controlChangeParty) public onlyInState(State.Active) {
        require(compareStrings(controlChangeParty, Licensor.name) || compareStrings(controlChangeParty, Licensee.name), "Invalid control change party.");

        if (compareStrings(controlChangeParty, Licensor.name)) {
            controlChangeLicensor = true;
        }

        if (compareStrings(controlChangeParty, Licensee.name)) {
            controlChangeLicensee = true;
            isTerminated = true;
            terminationDate = block.timestamp;
            currentState = State.Terminated;
            emit StateTransition(State.Active, State.Terminated);
        }

        emit ChangeOfControl();
    }

    function payRoyalty(uint256 annualNetSales) public onlyInState(State.Active) onlyParty(Licensee) {
        uint256 royalty;
        if (annualNetSales < 10e6) {
            royalty = annualNetSales * royaltyRates[0] / 100;
        } else if (annualNetSales <= 20e6) {
            royalty = annualNetSales * royaltyRates[1] / 100;
        } else if (annualNetSales <= 30e6) {
            royalty = annualNetSales * royaltyRates[2] / 100;
        } else {
            royalty = annualNetSales * royaltyRates[3] / 100;
        }

        payable(Licensor.wallet).transfer(royalty);
        emit PayRoyalty();
    }

    function notifyTermination() public onlyInState(State.Active) {
        require(block.timestamp < endDate, "Cannot notify after agreement end date.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateContract() public onlyInState(State.Active) {
        require(terminationNoticeDate != 0, "Termination notice not recorded.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;

        emit TerminateContract();
        emit StateTransition(State.Active, State.Terminated);
    }

    function sellRemainingStock() public onlyInState(State.Terminated) onlyParty(Licensee) {
        if (block.timestamp <= terminationDate + 180 days) {
            allowSellRemain = true;
        } else {
            allowSellRemain = false;
        }

        emit SellRemainingStock();
    }

    function transferMarketAuthorization() public onlyInState(State.Terminated) onlyParty(Licensee) {
        require(block.timestamp <= terminationDate + 90 days, "Transfer period expired.");
        marketAuthorizationTransfer = true;

        emit TransferMarketAuthorization();
    }

    function requestAudit() public onlyInState(State.Active) onlyParty(Licensor) {
        require(block.timestamp < endDate + (10 * 365 days), "Audit request period expired.");
        auditRequestedDate = block.timestamp;

        emit RequestAudit();
    }

    function completeAudit() public onlyInState(State.Active) onlyParty(Licensor) {
        require(auditRequestedDate != 0, "Audit request not recorded.");
        audited = true;

        emit CompleteAudit();
    }

    function breachContract(string memory breachType) public onlyInState(State.Active) {
        breachDate = block.timestamp;
        breachDetails = breachType;
        breachParty = msg.sender;

        emit BreachContract();
    }

    function remedyBreach() public onlyInState(State.Active) {
        require(msg.sender == breachParty, "Only the breaching party can remedy.");
        require(block.timestamp <= breachDate + 60 days, "Remediation period expired.");
        resetBreach();

        emit RemedyBreach();
    }

    function breachUnremedied() public onlyInState(State.Active) {
        require(block.timestamp > breachDate + 60 days, "Breach remedy period not completed.");
        require(bytes(breachDetails).length != 0, "Breach already remedied.");
        isTerminated = true;
        currentState = State.Violated;

        emit BreachUnremedied();
        emit StateTransition(State.Active, State.Violated);
    }

    function resetBreach() internal {
        breachDetails = "";
        breachParty = address(0);
    }

    function compareStrings(string memory a, string memory b) internal pure returns (bool) {
        return (keccak256(abi.encodePacked(a)) == keccak256(abi.encodePacked(b)));
    }

    receive() external payable {}
}

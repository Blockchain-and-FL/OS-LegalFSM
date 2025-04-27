pragma solidity ^0.8.0;

contract LicenseAgreement {
    // State variables
    address public licensor;
    address public licensee;
    bool public licensorSigned;
    bool public licenseeSigned;
    uint public signDate;
    uint public effectiveDate;
    uint public endDate;
    uint public patentExpiryDate;
    uint public terminationDate;
    bool public controlChangeLicensor;
    bool public controlChangeLicensee;
    bool public terminationNotice;
    bool public marketAuthorizationTransfer;
    uint public auditRequestedDate;
    bool public audited;
    string public breachDetails;
    uint public breachDate;
    bool public isTerminated;
    bool public allowSellRemain;

    // Royalty rates
    mapping (string => uint) public royaltyRates;

    // Events
    event SignContract(address indexed actor);
    event SetPatentExpiry(uint patentExpiryDate);
    event AutoTerminateAgreement();
    event ChangeOfControl(address indexed party);
    event PayRoyalty(uint annualNetSales);
    event NotifyTermination();
    event TerminateContract();
    event SellRemainingStock();
    event TransferMarketAuthorization();
    event RequestAudit();
    event CompleteAudit();
    event BreachContract(string breachType);
    event RemedyBreach();
    event BreachUnremedied();

    // Constructor
    constructor() {
        licensor = address("LicensorCorp");
        licensee = address("LicenseeInc");
        licensorSigned = false;
        licenseeSigned = false;
        signDate = 0;
        effectiveDate = 0;
        endDate = 0;
        patentExpiryDate = 0;
        terminationDate = 0;
        controlChangeLicensor = false;
        controlChangeLicensee = false;
        terminationNotice = false;
        marketAuthorizationTransfer = false;
        auditRequestedDate = 0;
        audited = false;
        breachDetails = "";
        breachDate = 0;
        isTerminated = false;
        allowSellRemain = true;

        // Initialize royalty rates
        royaltyRates["<$10M"] = 7;
        royaltyRates["$10M-$20M"] = 8;
        royaltyRates["$20M-$30M"] = 9;
        royaltyRates[">$30M"] = 10;
    }

    // State transitions
    function signContract(address actor) public {
        if (actor == licensor) {
            licensorSigned = true;
        } else if (actor == licensee) {
            licenseeSigned = true;
        }
        if (licensorSigned && licenseeSigned) {
            signDate = block.timestamp;
            effectiveDate = signDate;
            endDate = effectiveDate + 10 * 365 days;
            emit SignContract(actor);
        }
    }

    function setPatentExpiry(uint _patentExpiryDate) public {
        patentExpiryDate = _patentExpiryDate;
        endDate = max(endDate, patentExpiryDate);
        emit SetPatentExpiry(patentExpiryDate);
    }

    function autoTerminateAgreement() public {
        if (block.timestamp > endDate) {
            terminationDate = block.timestamp;
            isTerminated = true;
            emit AutoTerminateAgreement();
        }
    }

    function changeOfControl(address party) public {
        if (party == licensor) {
            controlChangeLicensor = true;
            licensee.transfer(address(this).balance);
        } else if (party == licensee) {
            controlChangeLicensee = true;
            isTerminated = true;
            terminationDate = block.timestamp;
            emit ChangeOfControl(party);
        }
    }

    function payRoyalty(uint annualNetSales) public {
        uint royalty = calculateRoyalty(annualNetSales);
        licensor.transfer(royalty);
        emit PayRoyalty(annualNetSales);
    }

    function notifyTermination() public {
        terminationNotice = true;
        emit NotifyTermination();
    }

    function terminateContract() public {
        if (terminationNotice) {
            terminationDate = block.timestamp;
            isTerminated = true;
            emit TerminateContract();
        }
    }

    function sellRemainingStock() public {
        if (block.timestamp - terminationDate <= 6 months) {
            allowSellRemain = true;
        } else {
            allowSellRemain = false;
        }
        emit SellRemainingStock();
    }

    function transferMarketAuthorization() public {
        if (block.timestamp - terminationDate <= 90 days) {
            marketAuthorizationTransfer = true;
        }
        emit TransferMarketAuthorization();
    }

    function requestAudit() public {
        if (block.timestamp < endDate + 10 years) {
            auditRequestedDate = block.timestamp;
            emit RequestAudit();
        }
    }

    function completeAudit() public {
        if (auditRequestedDate != 0) {
            audited = true;
            emit CompleteAudit();
        }
    }

    function breachContract(string memory breachType) public {
        breachDate = block.timestamp;
        breachDetails = breachType;
        emit BreachContract(breachType);
    }

    function remedyBreach() public {
        if (block.timestamp - breachDate <= 60 days) {
            breachDetails = "";
            breachDate = 0;
            emit RemedyBreach();
        }
    }

    function breachUnremedied() public {
        if (block.timestamp - breachDate > 60 days && breachDetails != "") {
            isTerminated = true;
            emit BreachUnremedied();
        }
    }

    // Helper functions
    function calculateRoyalty(uint annualNetSales) internal returns (uint) {
        // Implement royalty calculation logic based on royaltyRates
    }

    function max(uint a, uint b) internal pure returns (uint) {
        return a > b ? a : b;
    }
}

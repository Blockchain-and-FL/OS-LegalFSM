pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private provider;
    address private recipient;
    bool private providerSigned;
    bool private recipientSigned;
    uint private effectiveDate;
    uint private terminationDate;
    uint private terminationNoticePeriod;
    uint private terminationNoticeDate;
    bool private isTerminated;
    address private ipRights;
    bool private transferStatus;
    bool private writtenApproval;
    string private violationDetails;

    // Events
    event AgreementSigned(address indexed signer);
    event TerminationNotice(uint terminationNoticeDate);
    event AgreementTerminated();
    event IPRightsTransferred(address newOwner);
    event ContractTransferred();
    event BrandInfringementViolation(string details);

    // Modifiers
    modifier onlyProvider() {
        require(msg.sender == provider, "Only provider can perform this action");
        _;
    }

    modifier onlyRecipient() {
        require(msg.sender == recipient, "Only recipient can perform this action");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == provider || msg.sender == recipient, "Only either party can perform this action");
        _;
    }

    // Constructor
    constructor() {
        provider = address("TELCOSTAR PTE, LTD.");
        recipient = address("Ability Computer & Software Industries Ltd");
        providerSigned = false;
        recipientSigned = false;
        effectiveDate = 0;
        terminationDate = 1609459200; // 2020-12-31
        terminationNoticePeriod = 90 days;
        terminationNoticeDate = 0;
        isTerminated = false;
        ipRights = recipient;
        transferStatus = false;
    }

    // State transitions
    function signAgreement() public onlyEitherParty {
        if (msg.sender == provider) {
            providerSigned = true;
        } else {
            recipientSigned = true;
        }
        if (providerSigned && recipientSigned) {
            effectiveDate = block.timestamp;
            emit AgreementSigned(msg.sender);
        }
    }

    function notifyTermination() public onlyEitherParty {
        require(block.timestamp < terminationDate - terminationNoticePeriod, "Termination notice period has passed");
        terminationNoticeDate = block.timestamp;
        emit TerminationNotice(terminationNoticeDate);
    }

    function terminateAgreement() public onlyEitherParty {
        require(block.timestamp < terminationDate && terminationNoticeDate != 0, "Termination conditions not met");
        isTerminated = true;
        emit AgreementTerminated();
    }

    function transferIPRights() public onlyProvider {
        ipRights = recipient;
        emit IPRightsTransferred(recipient);
    }

    function requestTransfer(string memory writtenApproval_) public onlyRecipient {
        writtenApproval = true;
    }

    function transferContract() public onlyProvider {
        require(!transferStatus && writtenApproval, "Transfer conditions not met");
        transferStatus = true;
        emit ContractTransferred();
    }

    function brandInfringementViolate(string memory brandInfringement_) public onlyEitherParty {
        require(isTerminated && brandInfringement_ != "", "Brand infringement violation conditions not met");
        violationDetails = "Brand infringement after termination";
        emit BrandInfringementViolation(violationDetails);
    }
}

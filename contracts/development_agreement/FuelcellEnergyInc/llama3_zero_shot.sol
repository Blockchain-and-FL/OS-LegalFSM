pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    uint private executionDate;
    uint private effectivePeriod;
    uint private terminationNoticePeriod;
    uint private terminationNoticeDate;
    uint private terminationDate;
    string private generation1Usage;
    string[] private generation2Usage;
    bool private generation1UsageCheck;
    bool private generation2UsageCheck;
    bool private writtenApproval;
    address private patentOwnership;
    uint private changeInControlPeriod;
    bool private changeControl;
    uint private changeControlDate;
    uint private notifyChangeControlDate;
    uint private notifyTerminationOfChangeDate;

    // Events
    event SignAgreement(address indexed party);
    event AgreementExpired();
    event WrittenApprovalAcquired();
    event UsageRightsChecked();
    event ChangeOfControlHappened();
    event ChangeOfControlNotified();
    event TerminationOnChangeOfControl();
    event TerminationNotification();
    event AgreementTerminated();

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only party A can perform this action");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only party B can perform this action");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only either party A or B can perform this action");
        _;
    }

    // Constructor
    constructor() {
        partyA = address("EonMobil");
        partyB = address("FuelCell Energy(FCE)");
        effectivePeriod = 2 * 365 days;
        terminationNoticePeriod = 60 days;
        generation1Usage = "Carbon Capture";
        generation2Usage = ["Power Applications", "Hydrogen Applications"];
        changeInControlPeriod = 15 days;
        patentOwnership = partyA;
    }

    // State transitions
    function signAgreement() public {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else if (msg.sender == partyB) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
        }
        emit SignAgreement(msg.sender);
    }

    function checkAgreementExpiration() public {
        require(block.timestamp > executionDate + effectivePeriod, "Agreement has not expired yet");
        patentOwnership = partyA;
        terminationDate = block.timestamp;
        emit AgreementExpired();
    }

    function acquireWrittenApproval() public onlyPartyA {
        writtenApproval = true;
        emit WrittenApprovalAcquired();
    }

    function checkUsageRights(bool _generation1UsageCheck, bool _generation2UsageCheck) public onlyPartyB {
        generation1UsageCheck = _generation1UsageCheck;
        generation2UsageCheck = _generation2UsageCheck;
        if (!(_generation1UsageCheck || _generation2UsageCheck) || !writtenApproval) {
            terminationDate = block.timestamp;
            emit UsageRightsChecked();
        }
    }

    function happenChangeOfControl() public onlyPartyB {
        changeControl = true;
        changeControlDate = block.timestamp;
        emit ChangeOfControlHappened();
    }

    function notifyChangeOfControl() public onlyPartyB {
        require(block.timestamp - changeControlDate <= 1 days, "Change of control notification period has passed");
        notifyChangeControlDate = block.timestamp;
        emit ChangeOfControlNotified();
    }

    function notifyTerminationOnChangeOfControl() public onlyPartyA {
        require(changeControl, "No change of control has happened");
        notifyTerminationOfChangeDate = block.timestamp;
        emit TerminationOnChangeOfControl();
    }

    function terminateOnChangeOfControl() public onlyPartyB {
        require(block.timestamp - notifyTerminationOfChangeDate >= changeInControlPeriod, "Termination period has not passed");
        terminationDate = block.timestamp;
        emit AgreementTerminated();
    }

    function terminateNotification() public onlyEitherParty {
        terminationNoticeDate = block.timestamp;
        emit TerminationNotification();
    }

    function terminateAgreement() public {
        require(block.timestamp - terminationNoticeDate >= terminationNoticePeriod, "Termination notice period has not passed");
        patentOwnership = partyA;
        terminationDate = block.timestamp;
        emit AgreementTerminated();
    }
}

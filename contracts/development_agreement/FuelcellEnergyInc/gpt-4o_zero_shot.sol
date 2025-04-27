pragma solidity ^0.8.0;

contract FSM {
    // Contract Parties
    struct Party {
        string name;
        bool signed;
    }
    
    Party public partyA;
    Party public partyB;

    // Contract Data
    uint public executionDate;
    uint constant effectivePeriod = 2 * 365 days;
    uint constant terminationNoticePeriod = 60 days;
    uint public terminationNoticeDate;
    uint public terminationDate;
    
    string public generation1Usage;
    string[] public generation2Usage;
    bool public generation1UsageCheck;
    bool public generation2UsageCheck;
    bool public writtenApproval;
    
    string public patentOwnership;
    uint constant changeInControlPeriod = 15 days;
    bool public changeControl;
    
    // Change control dates
    uint public changeControlDate;
    uint public notifyChangeControlDate;
    uint public notifyTerminationOfChangeDate;

    enum State { Draft, Active, Expired, Terminated, Violated }
    State public state;

    event AgreementSigned(string actor);
    event AgreementExpired();
    event WrittenApprovalAcquired(bool approval);
    event UsageRightsChecked(bool generation1UsageCheck, bool generation2UsageCheck);
    event ChangeOfControlOccurred();
    event ChangeOfControlNotified();
    event TerminationOnChangeControlNotified();
    event TerminationNoticeGiven();
    event AgreementTerminated();
    
    modifier onlyParty(string memory actor) {
        require(keccak256(abi.encodePacked(actor)) == keccak256(abi.encodePacked(partyA.name)) ||
                keccak256(abi.encodePacked(actor)) == keccak256(abi.encodePacked(partyB.name)),
                "Only parties involved can invoke");
        _;
    }
    
    constructor() {
        partyA = Party("EonMobil", false);
        partyB = Party("FuelCell Energy(FCE)", false);
        executionDate = 1572480000; // 2019-10-31
        state = State.Draft;
        
        generation1Usage = "Carbon Capture";
        generation2Usage = ["Power Applications", "Hydrogen Applications"];
        
        patentOwnership = "EonMobil";
    }
    
    function signAgreement(string memory actor) public onlyParty(actor) {
        require(state == State.Draft, "Agreement is not in Draft state");
        
        if (keccak256(abi.encodePacked(actor)) == keccak256(abi.encodePacked(partyA.name))) {
            partyA.signed = true;
        } else if (keccak256(abi.encodePacked(actor)) == keccak256(abi.encodePacked(partyB.name))) {
            partyB.signed = true;
        }
        
        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            state = State.Active;
        }
        
        emit AgreementSigned(actor);
    }
    
    function checkAgreementExpiration() public {
        require(state == State.Active, "Agreement is not active");
        require(block.timestamp > executionDate + effectivePeriod, "Agreement is not expired");
        
        patentOwnership = partyA.name;
        terminationDate = block.timestamp;
        state = State.Expired;
        
        emit AgreementExpired();
    }
    
    function acquireWrittenApproval(bool approval) public {
        require(state == State.Active, "Agreement is not active");
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyA.name)), 
            "Only EonMobil can acquire approval");
            
        writtenApproval = approval;
        
        emit WrittenApprovalAcquired(approval);
    }
    
    function checkUsageRights(bool generation1Check, bool generation2Check) public {
        require(state == State.Active, "Agreement is not active");
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyB.name)), 
            "Only FCE can perform this check");
        
        generation1UsageCheck = generation1Check;
        generation2UsageCheck = generation2Check;
        
        if ((!generation1UsageCheck || !generation2UsageCheck) || !writtenApproval) {
            terminationDate = block.timestamp;
            state = State.Violated;
            emit UsageRightsChecked(generation1Check, generation2Check);
        }
    }
    
    function happenChangeOfControl() public {
        require(state == State.Active, "Agreement is not active");
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyB.name)), 
            "Only FCE can notify a change of control");
        
        changeControl = true;
        changeControlDate = block.timestamp;
        
        emit ChangeOfControlOccurred();
    }
    
    function notifyChangeOfControl() public {
        require(state == State.Active, "Agreement is not active");
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyB.name)),
            "Only FCE can notify a change of control");
        require(block.timestamp <= changeControlDate + 1 days, "Must notify within one day of change control");
        
        notifyChangeControlDate = block.timestamp;
        
        emit ChangeOfControlNotified();
    }
    
    function notifyTerminationOnChangeControl() public {
        require(state == State.Active, "Agreement is not active");
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyA.name)),
            "Only EonMobil can notify termination on change of control");
        require(changeControl, "Change control has not occurred");
        
        notifyTerminationOfChangeDate = block.timestamp;
        
        emit TerminationOnChangeControlNotified();
    }
    
    function terminateOnChangeOfControl() public {
        require(state == State.Active, "Agreement is not active");
        require(keccak256(abi.encodePacked(msg.sender)) == keccak256(abi.encodePacked(partyB.name)),
            "Only FCE can terminate on change of control");
        require(block.timestamp > notifyTerminationOfChangeDate + changeInControlPeriod, 
            "Cannot terminate yet, must wait the change in control period");
        
        terminationDate = block.timestamp;
        state = State.Terminated;
        
        emit AgreementTerminated();
    }
    
    function terminateNotification(string memory actor) public onlyParty(actor) {
        require(state == State.Active, "Agreement is not active");
        
        terminationNoticeDate = block.timestamp;
        
        emit TerminationNoticeGiven();
    }
    
    function terminateAgreement() public {
        require(state == State.Active, "Agreement is not active");
        require(block.timestamp > terminationNoticeDate + terminationNoticePeriod,
            "Cannot terminate yet, must wait past the termination notice period");
        
        patentOwnership = partyA.name;
        terminationDate = block.timestamp;
        state = State.Terminated;
        
        emit AgreementTerminated();
    }
}
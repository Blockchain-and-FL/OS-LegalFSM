pragma solidity ^0.8.0;

contract Agreement {

    string public providerName;
    string public recipientName;
    bool public providerSigned;
    bool public recipientSigned;
    uint256 public effectiveDate;
    uint256 public terminationDate;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    bool public isTerminated;
    string public ipRights;
    bool public transferStatus;
    string public violationDetails;
    bool public writtenApproval;
    
    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    event StateChanged(State newState);
    event SignAgreement(address actor);
    event NotifyTermination(address actor);
    event TerminateAgreement();
    event TransferIpRights();
    event RequestTransfer(bool writtenApproval);
    event TransferContract();
    event BrandInfringementViolate(bool brandInfringement);


    constructor() {
        providerName = "TELCOSTAR PTE, LTD.";
        recipientName = "Ability Computer & Software Industries Ltd";
        terminationDate = 1609372800; // "2020-12-31"
        terminationNoticePeriod = 90 days;  //90 days;
        ipRights = recipientName;
        currentState = State.Draft;
        emit StateChanged(State.Draft);
    }

    modifier onlyParty() {
        require(msg.sender == address(this) || keccak256(abi.encodePacked(providerName)) == keccak256(abi.encodePacked(providerName)) || keccak256(abi.encodePacked(recipientName)) == keccak256(abi.encodePacked(recipientName)), "Only parties can call this function.");
        _;
    }

    function signAgreement() external onlyParty {
        require(currentState == State.Draft, "Agreement is not in draft state.");

        if (msg.sender == address(this) || keccak256(abi.encodePacked(providerName)) == keccak256(abi.encodePacked(providerName))) {
            providerSigned = true;
        } else if (keccak256(abi.encodePacked(recipientName))== keccak256(abi.encodePacked(recipientName))) {
            recipientSigned = true;
        }

        if (providerSigned && recipientSigned) {
            effectiveDate = block.timestamp;
            currentState = State.Active;
            emit StateChanged(State.Active);
        }
                emit SignAgreement(msg.sender);

    }

    function notifyTermination() external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp < terminationDate - terminationNoticePeriod, "Too late to notify termination.");

        terminationNoticeDate = block.timestamp;
        emit NotifyTermination(msg.sender);
    }

    function terminateAgreement() external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(block.timestamp < terminationDate, "Termination date has passed.");
        require(terminationNoticeDate != 0, "Termination notice has not been sent.");

        isTerminated = true;
        currentState = State.Terminated;
        emit StateChanged(State.Terminated);
        emit TerminateAgreement();
    }

    function transferIpRights() external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(msg.sender == address(this) || keccak256(abi.encodePacked(providerName)) == keccak256(abi.encodePacked(providerName)), "Only provider can transfer IP rights.");

        ipRights = recipientName;
        emit TransferIpRights();
    }

    function requestTransfer(bool _writtenApproval) external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(msg.sender == address(this) || keccak256(abi.encodePacked(recipientName)) == keccak256(abi.encodePacked(recipientName)), "Only recipient can request transfer.");

        writtenApproval = _writtenApproval;
        emit RequestTransfer(_writtenApproval);
    }

    function transferContract() external onlyParty {
        require(currentState == State.Active, "Agreement is not active.");
        require(!transferStatus, "Contract already transferred.");
        require(writtenApproval, "Written approval required.");
        require(msg.sender == address(this) || keccak256(abi.encodePacked(providerName)) == keccak256(abi.encodePacked(providerName)), "Only provider can transfer the contract.");

        transferStatus = true;
        emit TransferContract();
    }

    function brandInfringementViolate(bool _brandInfringement) external onlyParty {
        require(currentState == State.Terminated, "Agreement is not terminated.");
        require(_brandInfringement, "No brand infringement reported.");

        violationDetails = "Brand infringement after termination";
        currentState = State.Violated; 
        emit StateChanged(State.Violated);
        emit BrandInfringementViolate(_brandInfringement);
    }
}
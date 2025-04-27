// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    address public provider = address(0x123); // Replace with actual provider address
    address public recipient = address(0x456); // Replace with actual recipient address

    string public providerName = "TELCOSTAR PTE, LTD.";
    string public recipientName = "Ability Computer & Software Industries Ltd";

    bool public providerSigned = false;
    bool public recipientSigned = false;

    uint256 public effectiveDate;
    string public terminationDate = "2020-12-31";
    uint256 public terminationNoticePeriod = 90 days;
    uint256 public terminationNoticeDate;
    bool public isTerminated = false;

    string public ipRights;
    bool public transferStatus = false;

    enum State { Draft, Active, Terminated, Violated }
    State public currentState;

    event AgreementSigned(address actor);
    event TerminationNotified(address actor, uint256 noticeDate);
    event AgreementTerminated();
    event IPRightsTransferred(string newRights);
    event ContractTransferred();
    event BrandInfringementViolation(string details);

    modifier onlyProvider() {
        require(msg.sender == provider, "Only provider can perform this action");
        _;
    }

    modifier onlyRecipient() {
        require(msg.sender == recipient, "Only recipient can perform this action");
        _;
    }

    modifier inState(State _state) {
        require(currentState == _state, "Invalid state");
        _;
    }

    constructor() {
        currentState = State.Draft;
    }

    function signAgreement() external inState(State.Draft) {
        if (msg.sender == provider) {
            providerSigned = true;
        } else if (msg.sender == recipient) {
            recipientSigned = true;
        }

        if (providerSigned && recipientSigned) {
            effectiveDate = block.timestamp;
            currentState = State.Active;
            emit AgreementSigned(msg.sender);
        }
    }

    function notifyTermination() external inState(State.Active) {
        require(block.timestamp <= parseDate(terminationDate) - terminationNoticePeriod, "Termination notice is too late");
        
        terminationNoticeDate = block.timestamp;
        emit TerminationNotified(msg.sender, terminationNoticeDate);
    }

    function terminateAgreement() external inState(State.Active) {
        require(block.timestamp <= parseDate(terminationDate), "Termination date has passed");
        require(terminationNoticeDate != 0, "No termination notice given");

        isTerminated = true;
        currentState = State.Terminated;
        emit AgreementTerminated();
    }

    function transferIpRights() external onlyProvider inState(State.Active) {
        ipRights = recipientName;
        emit IPRightsTransferred(ipRights);
    }

    function requestTransfer(bool writtenApproval) external onlyRecipient inState(State.Active) {
        // Logic for requesting transfer, potentially updating state based on some outcome
        // Placeholder since no action is specified
    }

    function transferContract(bool writtenApproval) external onlyProvider inState(State.Active) {
        require(!transferStatus, "Transfer already completed");
        require(writtenApproval, "Written approval required");

        transferStatus = true;
        emit ContractTransferred();
    }

    function brandInfringementViolate(bool brandInfringement) external inState(State.Terminated) {
        require(brandInfringement, "No brand infringement reported");

        currentState = State.Violated;
        emit BrandInfringementViolation("Brand infringement after termination");
    }

    function parseDate(string memory _date) private pure returns (uint256) {
        // A simple parser from date string to uint could be implemented here, but is omitted for brevity
        // Must be replaced by actual logic or precomputed timestamp
        return 1609372800; // Placeholder: 2020-12-31 in Unix timestamp
    }
}

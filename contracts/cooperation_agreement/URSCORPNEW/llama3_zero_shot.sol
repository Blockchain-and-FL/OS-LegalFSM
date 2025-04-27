pragma solidity ^0.8.0;

contract Agreement {
    // State variables
    address private partyA;
    address private partyB;
    bool private partyASigned;
    bool private partyBSigned;
    uint private executionDate;
    uint private annualMeeting2025;
    uint private cooperationPeriod;
    bool private materialBreach;
    uint private materialBreachNoticeDate;
    uint private materialBreachRemedyDeadline;
    bool private nonDisparagementActive;
    uint private terminationDate;
    bool private isTerminated;
    string private governingLaw;

    // Events
    event Signed(address indexed party);
    event BreachNonDisparagement(address indexed party, bool disparagingStatement);
    event RemediedMaterialBreach(address indexed party);
    event MaterialBreachUnremedied(address indexed party);
    event Terminated(address indexed party);

    // Modifiers
    modifier onlyPartyA() {
        require(msg.sender == partyA, "Only Party A can perform this action");
        _;
    }

    modifier onlyPartyB() {
        require(msg.sender == partyB, "Only Party B can perform this action");
        _;
    }

    modifier onlyEitherParty() {
        require(msg.sender == partyA || msg.sender == partyB, "Only either Party A or Party B can perform this action");
        _;
    }

    // Constructor
    constructor() {
        partyA = address(uint160(uint256(keccak256(abi.encodePacked("JANA Partners LLC")))));
        partyB = address(uint160(uint256(keccak256(abi.encodePacked("URS Corporation")))));
        annualMeeting2025 = uint256(keccak256(abi.encodePacked("2015-12-31")));
        governingLaw = "Delaware";
        nonDisparagementActive = true;
    }

    // State transitions
    function signAgreement() public onlyEitherParty {
        if (msg.sender == partyA) {
            partyASigned = true;
        } else {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            executionDate = block.timestamp;
            cooperationPeriod = executionDate + annualMeeting2025 - 30 days;
        }
        emit Signed(msg.sender);
    }

    function breachNonDisparagement(bool disparagingStatement) public onlyEitherParty {
        require(nonDisparagementActive && disparagingStatement, "Non-disparagement breach not active or no disparaging statement");
        materialBreach = true;
        materialBreachNoticeDate = block.timestamp;
        emit BreachNonDisparagement(msg.sender, disparagingStatement);
    }

    function remedyMaterialBreach() public onlyEitherParty {
        require(block.timestamp - materialBreachNoticeDate <= 3 days, "Remedy deadline not met");
        materialBreach = false;
        emit RemediedMaterialBreach(msg.sender);
    }

    function materialBreachUnremedied() public onlyEitherParty {
        require(block.timestamp > materialBreachRemedyDeadline && materialBreach, "Material breach not unremedied");
        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        emit MaterialBreachUnremedied(msg.sender);
    }

    function terminateAgreement() public onlyEitherParty {
        require(block.timestamp < cooperationPeriod && !materialBreach, "Termination not allowed");
        terminationDate = block.timestamp;
        isTerminated = true;
        nonDisparagementActive = false;
        emit Terminated(msg.sender);
    }

    // Getters
    function getPartyA() public view returns (address) {
        return partyA;
    }

    function getPartyB() public view returns (address) {
        return partyB;
    }

    function getExecutionDate() public view returns (uint) {
        return executionDate;
    }

    function getAnnualMeeting2025() public view returns (uint) {
        return annualMeeting2025;
    }

    function getCooperationPeriod() public view returns (uint) {
        return cooperationPeriod;
    }

    function getMaterialBreach() public view returns (bool) {
        return materialBreach;
    }

    function getMaterialBreachNoticeDate() public view returns (uint) {
        return materialBreachNoticeDate;
    }

    function getMaterialBreachRemedyDeadline() public view returns (uint) {
        return materialBreachRemedyDeadline;
    }

    function getNonDisparagementActive() public view returns (bool) {
        return nonDisparagementActive;
    }

    function getTerminationDate() public view returns (uint) {
        return terminationDate;
    }

    function getIsTerminated() public view returns (bool) {
        return isTerminated;
    }

    function getGoverningLaw() public view returns (string memory) {
        return governingLaw;
    }
}

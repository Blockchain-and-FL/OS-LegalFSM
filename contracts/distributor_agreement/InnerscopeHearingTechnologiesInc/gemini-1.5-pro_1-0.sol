pragma solidity ^0.8.0;

contract DistributionAgreement {

    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    uint256 public constant effectivePeriod = 3 * 365 days; // 3 years
    uint256 public constant renewalPeriod = 3 * 365 days; // 3 years
    bool public performanceGoalsAgreed;
    uint256 public constant terminationNoticePeriod = 90 days;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    string public territory;
    bool public exclusiveRights;
    bool public minimumPerformanceCheck;
    bool public writtenApprovalForCompetition;
    string public intellectualPropertyRights;
    bool public trademarkUsage;
    bool public isRenewed;
    uint256 public violationDate;


    event StateTransition(State from, State to);
    event sign_agreement();
    event evaluate_performance(bool performanceGoalsAgreed);
    event check_renewal_eligibility(bool isRenewed);
    event check_minimum_performance(bool minimumPerformanceCheck);
    event acquire_approval_Competition(bool writtenApprovalForCompetition);
    event engage_competition();
    event notify_termination();
    event terminate_after_notice();
    event report_product_improvement(string improvementDetails);
    event acquire_approval_trademarkUsage(bool trademarkUsage);
    event trademark_usage_violation();
  event make_payment();


    constructor(address partyAAddress, address partyBAddress) {
        partyA.name = "Erchonia Corporation";
        partyB.name = "InnerScope Hearing Technologies Inc(Distributor)";
        partyA.wallet = partyAAddress;
        partyB.wallet = partyBAddress;
        territory = "Defined in Exhibit B";
        exclusiveRights = true;
        intellectualPropertyRights = partyA.name;
        currentState = State.draft;
    }


    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            endDate = executionDate + effectivePeriod;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function evaluatePerformance(bool _performanceGoalsAgreed) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        performanceGoalsAgreed = _performanceGoalsAgreed;
        emit evaluate_performance(_performanceGoalsAgreed);
    }

    function checkRenewalEligibility() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(performanceGoalsAgreed, "Performance goals not agreed.");
        require(block.timestamp >= endDate - 90 days , "Not within renewal period.");

        isRenewed = true;
        endDate = endDate + renewalPeriod;
        emit check_renewal_eligibility(isRenewed);
    }

    function checkMinimumPerformance(bool _minimumPerformanceCheck) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
         if(!_minimumPerformanceCheck){
             exclusiveRights = false;
        violationDate = block.timestamp;
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
         }
        
        minimumPerformanceCheck = _minimumPerformanceCheck;


        emit check_minimum_performance(_minimumPerformanceCheck);
    }

    function acquireApprovalForCompetition(bool _writtenApprovalForCompetition) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        writtenApprovalForCompetition = _writtenApprovalForCompetition;
        emit acquire_approval_Competition(_writtenApprovalForCompetition);
    }

    function engageCompetition() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(!writtenApprovalForCompetition, "Written approval obtained.");

        violationDate = block.timestamp;
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit engage_competition();
    }


    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        terminationNoticeDate = block.timestamp;
        emit notify_termination();
    }

    function terminateAfterNotice() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp >= terminationNoticeDate + terminationNoticePeriod, "Termination notice period not passed.");
           terminationDate = block.timestamp;
           currentState = State.terminated;
              emit StateTransition(State.active, State.terminated);
        emit terminate_after_notice();
    }

    function reportProductImprovement(string memory _improvementDetails) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");

        intellectualPropertyRights = partyA.name;  // Assuming improvements belong to partyA.
        emit report_product_improvement(_improvementDetails);
    }

    function acquireApprovalTrademarkUsage(bool _trademarkUsage) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        trademarkUsage = _trademarkUsage;
        emit acquire_approval_trademarkUsage(_trademarkUsage);

    }

    function trademarkUsageViolation() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized party.");
        require(!trademarkUsage, "Trademark usage approved.");

        violationDate = block.timestamp;
        currentState = State.violated;
        emit StateTransition(State.active, State.violated);
        emit trademark_usage_violation();

    }


       function safeTransfer(address payable _to, uint256 _amount) internal {
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }
}
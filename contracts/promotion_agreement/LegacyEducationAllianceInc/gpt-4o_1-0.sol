// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract FSMContract {
    address public partyAWallet;
    address public partyBWallet;
    bool public partyASigned = false;
    bool public partyBSigned = false;
    uint256 public executionDate = 1734892800; // 2023-12-23 in UNIX Timestamp
    uint256 public endDate;
    bool public isRenewed = false;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    bool public isTerminated = false;
    uint256 public actualSales = 0;
    uint256[] public royaltyPaymentHistory;
    bool private IPLicenseOffered = false;
    uint256 private IPDate;
    event StateTransition(State from, State to);

    enum State { Draft, Active, Terminated }
    State public currentState;

    constructor(address _partyAWallet, address _partyBWallet) {
        partyAWallet = _partyAWallet;
        partyBWallet = _partyBWallet;
        if (currentState == State.Draft) {
            endDate = executionDate + (5 * 365 days);
        }
    }

    modifier onlyState(State _state) {
        require(currentState == _state, "Invalid state transition.");
        _;
    }

    // State: Draft
    function signAgreement() public onlyState(State.Draft) {
        if (msg.sender == partyAWallet) {
            partyASigned = true;
        } else if (msg.sender == partyBWallet) {
            partyBSigned = true;
        }
        if (partyASigned && partyBSigned) {
            endDate = executionDate + (5 * 365 days);
            currentState = State.Active;
            emit StateTransition(State.Draft, State.Active);
        }
    }

    // State: Active
    function contractRenewalCheck() public onlyState(State.Active) {
        require(block.timestamp > endDate, "Contract not ended yet.");
        require(!isTerminated, "Contract is terminated.");
        endDate += (5 * 365 days);
        isRenewed = true;
    }

    function notifyTermination() public onlyState(State.Active) {
        require(block.timestamp <= endDate - 90 days, "Termination notice period passed.");
        terminationNoticeDate = block.timestamp;
    }
    
    function terminateAgreement() public onlyState(State.Active) {
        require(block.timestamp <= endDate, "End date passed.");
        require(terminationNoticeDate != 0, "No termination notice given.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
    }

    function breachSalesTarget(uint256 _actualSales) public onlyState(State.Active) {
        require(msg.sender == partyAWallet, "Unauthorized actor.");
        require(block.timestamp > executionDate + 365 days, "Sales target period not yet concluded.");
        require(_actualSales < 1000000, "Sales target met.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
    }

    function payRoyaltyFee(uint256 monthlyFee, uint256 monthlyRoyaltyFee, uint256 salesRoyaltyFee) public onlyState(State.Active) payable {
        require(msg.sender == partyBWallet, "Unauthorized actor.");
        require(block.timestamp > executionDate + (6 * 30 days), "Royalty period not yet concluded.");
        
        if (monthlyFee > monthlyRoyaltyFee && monthlyFee > salesRoyaltyFee && monthlyFee > 200000) {
            (bool success,) = payable(partyAWallet).call{value: monthlyFee}("");
            require(success, "Transfer failed.");
        }
        royaltyPaymentHistory.push(monthlyFee);
    }

    function notifyTerminationByRoyalty() public onlyState(State.Active) {
        require(msg.sender == partyAWallet, "Unauthorized actor.");
        uint continuousMonths = 0;
        for (uint i = royaltyPaymentHistory.length; i > 0 && continuousMonths < 6; i--) {
            if (royaltyPaymentHistory[i - 1] >= 200000) break;
            continuousMonths++;
        }
        require(continuousMonths >= 6, "Royalty payments have been sufficient.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.Terminated;
        emit StateTransition(State.Active, State.Terminated);
    }

    function offerIPLicense(bytes memory IPDetails, uint256 developmentCost) public onlyState(State.Active) {
        require(msg.sender == partyBWallet, "Unauthorized actor.");
        require(block.timestamp <= endDate, "Effective period expired.");
        IPLicenseOffered = true;
        IPDate = block.timestamp;
    }

    function useIntellectualProperty() public onlyState(State.Active) payable {
        require(msg.sender == partyAWallet, "Unauthorized actor.");
        require(IPLicenseOffered, "No IP license offered.");
        require(block.timestamp <= IPDate + 90 days, "IP usage period expired.");
        (bool success,) = payable(partyBWallet).call{value: developmentCost}("");
        require(success, "Transfer failed.");
    }

    function provideInsuranceProof(bytes memory insuranceProof, uint256 insuranceCoverage) public onlyState(State.Active) {
        require(msg.sender == partyBWallet, "Unauthorized actor.");
        require(insuranceCoverage >= 10000000, "Insufficient insurance coverage.");
        // Handle insurance proof storage
    }
}

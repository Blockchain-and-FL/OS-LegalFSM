// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract ContractAgreement {

    enum State { draft, active, terminated, violated }
    State public currentState;

    struct Party {
        string name;
        address payable wallet;
        bool signed;
        uint256 revenueShare;
        bool breach;
    }

    Party public partyA;
    Party public partyB;

    uint256 public executionDate;
    uint256 public endDate;
    bool public isRenewed;
    uint256 public renewPeriod;
    uint256 public terminationNoticePeriod;
    uint256 public terminationNoticeDate;
    uint256 public terminationDate;
    uint256 public defaultTraffic;
    uint256 public nonDefaultTraffic;
    uint256 public revenueShareDefault;
    uint256 public revenueShareNonDefault;



    bool public isTerminated;
    bool public isViolated;
    string public violationDetails;
    uint256 public violationDate;
    uint256 public threshold = 50000;

    event StateTransition(State from, State to);
    event sign_agreement();
    event renew_decision(bool decision);
    event breach_contract_notice(uint256 revenueShare);
    event breach_contract();
    event revenue_share_calculation(uint256 defaultTraffic, uint256 nonDefaultTraffic);
    event misuse_information(bool commercialUse);
    event transfer_violation(bool thirdPartyTransfer);


    constructor(address payable _partyA, address payable _partyB, uint256 _endDate) {
        partyA.name = "Beike Internet Security Technology Co., Ltd.";
        partyB.name = "Baidu Online Network Technology (Beijing) Co., Ltd.";
        partyA.wallet = _partyA;
        partyB.wallet = _partyB;
        renewPeriod = 12 * 30 days;
        terminationNoticePeriod = 30 days;
        endDate = _endDate;
        currentState = State.draft;
    }



    function signAgreement() public {
        require(currentState == State.draft, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");

        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        if (partyA.signed && partyB.signed) {
            executionDate = block.timestamp;
            currentState = State.active;
            emit StateTransition(State.draft, State.active);
        }
        emit sign_agreement();
    }

    function renewDecision(bool both_renew_decision) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < endDate - 30 days, "Renewal period passed.");
        require(!isTerminated, "Contract already terminated.");

        if (both_renew_decision) {
            isRenewed = true;
            endDate = endDate + renewPeriod;
        } else {
            currentState = State.terminated;
            terminationDate = block.timestamp;
            isTerminated = true;
            emit StateTransition(State.active, State.terminated);
        }

        emit renew_decision(both_renew_decision);
    }


    function breachContractNotice(uint256 revenueShare) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");

        partyA.revenueShare = revenueShare;
        partyB.breach = true;
        isViolated = true;

        emit breach_contract_notice(revenueShare);
    }


     function breachContract() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(partyB.breach, "No breach notice recorded.");

        violationDate = block.timestamp;
        isViolated = true;
        currentState = State.violated;
        payable(partyA.wallet).transfer(partyA.revenueShare * 30 / 100);
        emit StateTransition(State.active, State.violated);
        emit breach_contract();

    }



    function revenueShareCalculation(uint256 _defaultTraffic, uint256 _nonDefaultTraffic) public {
        require(currentState == State.active, "Invalid state transition.");

        defaultTraffic = _defaultTraffic;
        nonDefaultTraffic = _nonDefaultTraffic;

        if (defaultTraffic < threshold) {
            revenueShareDefault = 5;
            revenueShareNonDefault = 8;
        } else {
            revenueShareDefault = 10;
            revenueShareNonDefault = 16;
        }

        emit revenue_share_calculation(defaultTraffic, nonDefaultTraffic);
    }



    function misuseInformation(bool commercialUse) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(commercialUse, "Commercial use not confirmed.");

        currentState = State.violated;
        violationDate = block.timestamp;
       violationDetails = "Commercial use of Party B's information";
       emit StateTransition(State.active, State.violated);
        emit misuse_information(commercialUse);
    }


    function transferViolation(bool thirdPartyTransfer) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized party.");
        require(thirdPartyTransfer, "Third party transfer not confirmed.");

        currentState = State.violated;
        violationDate = block.timestamp;
        violationDetails = "Transfer of rights to third party";
        emit StateTransition(State.active, State.violated);
        emit transfer_violation(thirdPartyTransfer);

    }


}
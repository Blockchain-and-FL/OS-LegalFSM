// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract MultiPartyAgreementFSM {

    // Define actor structures
    struct Party {
        string name;
        address wallet;
        bool signed;
    }

    // Define roles
    Party public partyA;
    Party public partyB;

    // Contract states
    enum State { drafted, active, terminated, violated }
    State public currentState;

    // Timestamps and durations
    uint public executionDate;
    uint public signDate;
    uint public effectivePeriod;
    uint public terminationNoticePeriod;
    uint public terminationNoticeDate;
    uint public terminationDate;
    uint public firstSaleDate;
    uint public remedyDate;

    // Contract specific variables
    uint public marketShareRequirement;
    bool public marketShareAchieved;
    bool public competitiveProductSold;
    bool public controlChange;
    bool public isCompetitor;
    bool public isTerminated;
    string public IPRightsOwner;
    bool public transferStatus;
    bool public auditStatus;
    uint public royaltyRatePreSale;
    uint public royaltyRatePostSale;
    bool public minimumResourceCommitment;
    bool public jointInventions;
    bool public trademarkLicenseGranted;
    address public biologicsLicense;
    uint public costPrice;

    // Violation details
    string public violationDetails;
    uint public violationDate;

    event StateTransition(State from, State to);
    event SignAgreement(address actor);
    event RecordFirstSale();
    event CheckMarketShare();
    event CheckRemedyPeriod();
    event SellCompetitiveProduct();
    event ChangeControl();
    event PayRoyalty();
    event ConductAudit();
    event CreateJointInvention();
    event GrantTrademarkLicense();
    event NotifyTermination();
    event TerminateAgreement();
    event TransferBiologicsLicense();
    event HandleInventory();
    event PoachEmployee();

    constructor(address _partyA, address _partyB) {
        partyA.name = "Bioeq IP AG";
        partyB.name = "Coherus BioSciences, Inc.";
        partyA.wallet=_partyA;
        partyB.wallet=_partyB;
        currentState = State.drafted;
        executionDate = 1572652800; // 2019-11-02
        effectivePeriod = 5 * 365 days;
        terminationNoticePeriod = 18 * 30 days;
        marketShareRequirement = 20;
        royaltyRatePreSale = 10;
        royaltyRatePostSale = 15;
        biologicsLicense = _partyB;
        costPrice = 500;
        IPRightsOwner=partyA.name;
    }

    function transferTo(address payable _to, uint256 _amount) internal {
        require(address(this).balance >= _amount,"Insufficient balance");
        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Transfer failed.");
    }

    function signAgreement() public {
        require(currentState == State.drafted, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        if (msg.sender == partyA.wallet) {
            partyA.signed = true;
        } else if (msg.sender == partyB.wallet) {
            partyB.signed = true;
        }

        emit SignAgreement(msg.sender);

        if (partyA.signed && partyB.signed) {
            signDate = block.timestamp;
            currentState = State.active;
            emit StateTransition(State.drafted, State.active);
        }
    }

    function recordFirstSale() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized actor.");
        require(block.timestamp <= (executionDate + effectivePeriod), "Outside effective period.");
        require(firstSaleDate == 0, "First sale already recorded.");

        firstSaleDate = block.timestamp;
        emit RecordFirstSale();
    }

    function checkMarketShare(uint marketShare) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized actor.");
        require(block.timestamp > firstSaleDate, "First sale not yet conducted.");
        if (marketShare < marketShareRequirement && remedyDate != 0) {
            remedyDate = block.timestamp;
        } else {
            marketShareAchieved = true;
        }
        emit CheckMarketShare();
    }

    function checkRemedyPeriod(uint marketShare) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized actor.");
        require(block.timestamp > remedyDate + 3 *30 days, "Remedy period not completed.");
        if (marketShare < marketShareRequirement) {
            terminationDate = block.timestamp;
            isTerminated = true;
            currentState = State.terminated;
            emit StateTransition(State.active, State.terminated);
        }
        emit CheckRemedyPeriod();
    }

    function sellCompetitiveProduct(bool competitiveProductSold) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized actor.");
        require(competitiveProductSold, "Competitive product not sold.");
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit SellCompetitiveProduct();
        emit StateTransition(State.active, State.terminated);
    }

    function changeControl(bool controlChanged, bool newIsCompetitor) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized actor.");
        require(controlChanged && newIsCompetitor, "Control change or competitor status unmet.");
        isTerminated = true;
        terminationDate = block.timestamp;
        currentState = State.terminated;
        emit ChangeControl();
        emit StateTransition(State.active, State.terminated);
    }

    function payRoyalty(uint saleAmount) public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized actor.");
        require(block.timestamp > executionDate, "Cannot pay royalty yet.");
        uint royalty;
        if (firstSaleDate == 0) {
            firstSaleDate = block.timestamp;
            royalty = (saleAmount * royaltyRatePreSale) / 100;
        } else {
            royalty = (saleAmount * royaltyRatePostSale) / 100;
        }
        transferTo(payable(partyA.wallet),royalty);
        emit PayRoyalty();
    }

    function conductAudit() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet, "Unauthorized actor.");
        require(block.timestamp > executionDate, "Audit not permissible.");
        require(block.timestamp <= (executionDate + effectivePeriod), "Audit outside effective period.");
        auditStatus = true;
        emit ConductAudit();
    }

    function createJointInvention() public  {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp > executionDate, "Joint invention not permissible.");
        require(block.timestamp <= (executionDate + effectivePeriod), "Outside effective period.");
        jointInventions = true;
        // Grant non-exclusive, royalty-free, global license to both parties
        emit CreateJointInvention();
    }

    function grantTrademarkLicense() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized actor.");
        require(isTerminated, "Agreement not terminated.");
        require(!trademarkLicenseGranted, "Trademark license already granted.");
        trademarkLicenseGranted = true;
        emit GrantTrademarkLicense();
    }

    function notifyTermination() public {
        require(currentState == State.active, "Invalid state transition.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp < (terminationNoticePeriod + terminationDate), "Outside termination notice period.");
        require(block.timestamp > firstSaleDate + 12 * 30 days, "12-month requirement unmet.");
        terminationNoticeDate = block.timestamp;
        emit NotifyTermination();
    }

    function terminateAgreement() public {
        require(currentState == State.active, "Invalid state transition.");
        require(block.timestamp < (executionDate + effectivePeriod), "Past agreement period.");
        require(terminationNoticeDate != 0, "Termination notice not yet recorded.");
        terminationDate = block.timestamp;
        isTerminated = true;
        currentState = State.terminated;
        emit TerminateAgreement();
        emit StateTransition(State.active, State.terminated);
    }

    function transferBiologicsLicense() public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized actor.");
        require(block.timestamp <= terminationDate + 30 days, "Past biologics license transfer period.");
        biologicsLicense = partyA.wallet;
        emit TransferBiologicsLicense();
    }

    function handleInventory(string memory inventoryDecision, uint inventoryQuantity) public {
        require(currentState == State.terminated, "Invalid state transition.");
        require(msg.sender == partyB.wallet, "Unauthorized actor.");

        if (block.timestamp <= terminationDate + 45 days) {
            if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256("sell")) {
                //
            } else if (keccak256(abi.encodePacked(inventoryDecision)) == keccak256("transfer")) {
                uint transferAmount = inventoryQuantity * costPrice;
                transferTo(payable(partyA.wallet),transferAmount);
            }
        }
        emit HandleInventory();
    }

    function poachEmployee(bool isHiredEmployee) public {
        require(currentState == State.active, "Invalid state for poaching.");
        require(msg.sender == partyA.wallet || msg.sender == partyB.wallet, "Unauthorized party.");
        require(block.timestamp <= executionDate + 8 * 365 days, "No-poach clause period expired.");
        require(isHiredEmployee, "No employee poached.");
        violationDate = block.timestamp;
        violationDetails = "Violation of no-poach clause";
        currentState = State.violated;
        emit PoachEmployee();
        emit StateTransition(State.active, State.violated);
    }

}
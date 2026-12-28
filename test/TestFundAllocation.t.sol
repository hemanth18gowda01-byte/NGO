// SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {NGORegistry} from "../src/NGORegistry.sol";
import {CampaignManager} from "../src/CampaignManager.sol";
import {FundAllocation} from "../src/FundAllocation.sol";

contract TestFundAllocation is Test {
    NGORegistry private ngoRegistry;
    CampaignManager private campaignManager;
    FundAllocation private fundAllocation;
    address private ngo = makeAddr("allocation NGO");
    address private recipient = makeAddr("recipient");
    bytes32 private campaignId;

    function setUp() public {
        ngoRegistry = new NGORegistry();
        campaignManager = new CampaignManager(address(ngoRegistry));
        fundAllocation = new FundAllocation(address(campaignManager));
        _registerAndActivateNGO();
        campaignId = _createCampaign();
    }

    function testCampaignNGOCanProposeAllocation() public {
        uint256 amount = 1 ether;
        bytes32 documentReference = bytes32(uint256(3));
        bytes32 allocationId =
            keccak256(abi.encodePacked(campaignId, recipient, amount, documentReference, block.timestamp));

        vm.prank(ngo);
        fundAllocation.proposeAllocation(campaignId, recipient, amount, documentReference);

        (
            ,
            bytes32 campaignID,
            address addressOfNGO,
            address recipientWalletAddress,
            uint256 proposedAmount,,
            FundAllocation.FundAllocationStatus fundAllocationStatus
        ) = fundAllocation.getAllocation(allocationId);
        assertEq(campaignID, campaignId);
        assertEq(addressOfNGO, ngo);
        assertEq(recipientWalletAddress, recipient);
        assertEq(proposedAmount, amount);
        assertEq(uint256(fundAllocationStatus), uint256(FundAllocation.FundAllocationStatus.Pending));
    }

    function testOtherAccountCannotProposeAllocation() public {
        vm.prank(makeAddr("not campaign NGO"));
        vm.expectRevert(FundAllocation.FundAllocation__OnlyAdminCanChange.selector);
        fundAllocation.proposeAllocation(campaignId, recipient, 1 ether, bytes32(uint256(3)));
    }

    function _registerAndActivateNGO() private {
        vm.prank(ngo);
        ngoRegistry.registryNGO("Allocation NGO", ngo, bytes32(uint256(1)));
        vm.prank(ngo);
        ngoRegistry.setNGOVerficationOfInput(ngo);
        ngoRegistry.setFinalVerfication(ngo, NGORegistry.VerificationStatus.Success);
        ngoRegistry.setNGOActive(ngo);
    }

    function _createCampaign() private returns (bytes32 id) {
        string memory name = "Allocation campaign";
        bytes32 documentReference = bytes32(uint256(2));
        uint256 target = 5 ether;
        uint256 startTime = block.timestamp + 1;
        uint256 endTime = startTime + 1 days;
        id = keccak256(abi.encodePacked(name, documentReference, target, startTime, endTime, block.timestamp));

        vm.prank(ngo);
        campaignManager.createCampaign(name, documentReference, target, startTime, endTime);
    }

    function testFundAllocationStatus() public {
        uint256 amount = 1 ether;
        bytes32 documentReference = bytes32("NGO");
        bytes32 allocationId =
            keccak256(abi.encodePacked(campaignId, recipient, amount, documentReference, block.timestamp));

        vm.startPrank(ngo);
        fundAllocation.proposeAllocation(campaignId, recipient, amount, documentReference);
        fundAllocation.approveAllocation(allocationId);
        (,,,,,, FundAllocation.FundAllocationStatus status1) = fundAllocation.getAllocation(allocationId);
        assert(uint256(status1) == uint256(FundAllocation.FundAllocationStatus.Approved));
        fundAllocation.rejectAllocation(allocationId);
        (,,,,,, FundAllocation.FundAllocationStatus status2) = fundAllocation.getAllocation(allocationId);
        assert(uint256(status2) == uint256(FundAllocation.FundAllocationStatus.Rejected));
        fundAllocation.releaseAllocation(allocationId);
        (,,,,,, FundAllocation.FundAllocationStatus status3) = fundAllocation.getAllocation(allocationId);
        assert(uint256(status3) == uint256(FundAllocation.FundAllocationStatus.Released));
        vm.stopPrank();
    }

    function testGetAllocation() public {
        uint256 amount = 1 ether;
        bytes32 documentReference = bytes32("NGO");
        bytes32 allocationId =
            keccak256(abi.encodePacked(campaignId, recipient, amount, documentReference, block.timestamp));

        vm.prank(ngo);
        fundAllocation.proposeAllocation(campaignId, recipient, amount, documentReference);

        (
            ,
            bytes32 campaignID,
            address addressOfNGO,
            address recipientWalletAddress,
            uint256 proposedAmount,,
            FundAllocation.FundAllocationStatus fundAllocationStatus
        ) = fundAllocation.getAllocation(allocationId);
        assertEq(campaignID, campaignId);
        assertEq(addressOfNGO, ngo);
        assertEq(recipientWalletAddress, recipient);
        assertEq(proposedAmount, amount);
        assertEq(uint256(fundAllocationStatus), uint256(FundAllocation.FundAllocationStatus.Pending));
    }
}

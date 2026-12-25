// SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {NGORegistry} from "../src/NGORegistry.sol";
import {CampaignManager} from "../src/CampaignManager.sol";

contract TestCampaignManager is Test {
    NGORegistry private ngoRegistry;
    CampaignManager private campaignManager;
    address private ngo = makeAddr("campaign NGO");

    function setUp() public {
        ngoRegistry = new NGORegistry();
        campaignManager = new CampaignManager(address(ngoRegistry));
        _registerAndActivateNGO(ngo);
    }

    function testCreateCampaignStoresCampaignDetails() public {
        bytes32 campaignId = _createCampaign(ngo);
        CampaignManager.CampaignInfo memory campaign = campaignManager.getCampaign(campaignId);

        assertEq(campaign.campaignId, campaignId);
        assertEq(campaign.addressOfNGO, ngo);
        assertEq(campaign.campaignName, "Community support");
        assertEq(campaign.targetedRevenue, 5 ether);
        assertFalse(campaign.statusOfCampign);
        assertEq(campaign.balanceAmount, 0);
    }

    function testUnverifiedAccountCannotCreateCampaign() public {
        vm.prank(makeAddr("unverified"));
        vm.expectRevert(CampaignManager.CampaignManager__OnlyNGO.selector);
        campaignManager.createCampaign(
            "Community support", bytes32(uint256(1)), 5 ether, block.timestamp + 1, block.timestamp + 1 days
        );
    }

    function testOnlyCampaignNGOCanUpdateCampaign() public {
        bytes32 campaignId = _createCampaign(ngo);
        address anotherNgo = makeAddr("another NGO");
        _registerAndActivateNGO(anotherNgo);

        vm.prank(anotherNgo);
        vm.expectRevert(CampaignManager.CampaignManager__OnlyNGO.selector);
        campaignManager.updateCampaignMetadata(campaignId, 8 ether, block.timestamp + 2, block.timestamp + 2 days, true);
    }

    function testNGOCanUpdateCampaignStatusAndMetadata() public {
        bytes32 campaignId = _createCampaign(ngo);

        vm.prank(ngo);
        campaignManager.setCampaignStatus(campaignId);
        vm.prank(ngo);
        campaignManager.updateCampaignMetadata(campaignId, 8 ether, block.timestamp + 2, block.timestamp + 2 days, true);

        CampaignManager.CampaignInfo memory campaign = campaignManager.getCampaign(campaignId);
        assertEq(campaign.targetedRevenue, 8 ether);
        assertTrue(campaign.statusOfCampign);
    }

    function _registerAndActivateNGO(address ngoAddress) private {
        vm.prank(ngoAddress);
        ngoRegistry.registryNGO("Test NGO", ngoAddress, bytes32(uint256(uint160(ngoAddress))));
        vm.prank(ngoAddress);
        ngoRegistry.setNGOVerficationOfInput(ngoAddress);
        ngoRegistry.setFinalVerfication(ngoAddress, NGORegistry.VerificationStatus.Success);
        ngoRegistry.setNGOActive(ngoAddress);
    }

    function _createCampaign(address campaignOwner) private returns (bytes32 campaignId) {
        string memory name = "Community support";
        bytes32 documentReference = bytes32(uint256(1));
        uint256 target = 5 ether;
        uint256 startTime = block.timestamp + 1;
        uint256 endTime = startTime + 1 days;
        campaignId = keccak256(abi.encodePacked(name, documentReference, target, startTime, endTime, block.timestamp));

        vm.prank(campaignOwner);
        campaignManager.createCampaign(name, documentReference, target, startTime, endTime);
    }
}

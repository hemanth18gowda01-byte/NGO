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

    function testConstructorRejectsZeroRegistry() public {
        vm.expectRevert(CampaignManager.CampaignManager__InvalidCampaign.selector);
        new CampaignManager(address(0));
    }

    function testUnverifiedAccountCannotCreateCampaign() public {
        vm.prank(makeAddr("unverified"));
        vm.expectRevert(CampaignManager.CampaignManager__OnlyNGO.selector);
        campaignManager.createCampaign(
            "Community support", bytes32(uint256(1)), 5 ether, block.timestamp + 1, block.timestamp + 1 days
        );
    }

    function testCreateCampaignRejectsInvalidMetadata() public {
        uint256 startTime = block.timestamp + 1;
        uint256 endTime = startTime + 1 days;

        vm.startPrank(ngo);
        vm.expectRevert(CampaignManager.CampaignManager__InvalidCampaign.selector);
        campaignManager.createCampaign("", bytes32(uint256(1)), 5 ether, startTime, endTime);
        vm.expectRevert(CampaignManager.CampaignManager__InvalidCampaign.selector);
        campaignManager.createCampaign("Campaign", bytes32(0), 5 ether, startTime, endTime);
        vm.expectRevert(CampaignManager.CampaignManager__InvalidCampaign.selector);
        campaignManager.createCampaign("Campaign", bytes32(uint256(1)), 0, startTime, endTime);
        vm.expectRevert(CampaignManager.CampaignManager__InvalidCampaign.selector);
        campaignManager.createCampaign("Campaign", bytes32(uint256(1)), 5 ether, startTime, startTime);
        vm.stopPrank();
    }

    function testOnlyCampaignNGOCanUpdateCampaign() public {
        bytes32 campaignId = _createCampaign(ngo);
        address anotherNgo = makeAddr("another NGO");
        _registerAndActivateNGO(anotherNgo);

        vm.prank(anotherNgo);
        vm.expectRevert(CampaignManager.CampaignManager__OnlyNGO.selector);
        campaignManager.updateCampaignMetadata(campaignId, 8 ether, block.timestamp + 2, block.timestamp + 2 days, true);
    }

    function testOnlyCampaignNGOCanSetCampaignStatus() public {
        bytes32 campaignId = _createCampaign(ngo);
        address anotherNgo = makeAddr("another NGO");
        _registerAndActivateNGO(anotherNgo);

        vm.prank(anotherNgo);
        vm.expectRevert(CampaignManager.CampaignManager__OnlyNGO.selector);
        campaignManager.setCampaignStatus(campaignId);
    }

    function testNGOCanUpdateCampaignStatusAndMetadata() public {
        bytes32 campaignId = _createCampaign(ngo);

        vm.prank(ngo);
        campaignManager.setCampaignStatus(campaignId);
        vm.prank(ngo);
        vm.expectRevert(CampaignManager.CampaignManager___AlreadyInProcess.selector);
        campaignManager.setCampaignStatus(campaignId);

        vm.prank(ngo);
        campaignManager.updateCampaignMetadata(campaignId, 8 ether, block.timestamp + 2, block.timestamp + 2 days, true);

        CampaignManager.CampaignInfo memory campaign = campaignManager.getCampaign(campaignId);
        assertEq(campaign.targetedRevenue, 8 ether);
        assertTrue(campaign.statusOfCampign);
    }

    function testOnlyGovernmentCanConfigureDonationVault() public {
        address vault = makeAddr("donation vault");

        vm.prank(ngo);
        vm.expectRevert(CampaignManager.CampaignManager__OnlyGovernment.selector);
        campaignManager.setDonationVault(vault);

        vm.expectRevert(CampaignManager.CampaignManager__InvalidCampaign.selector);
        campaignManager.setDonationVault(address(0));

        campaignManager.setDonationVault(vault);
        assertEq(campaignManager.donationVault(), vault);
    }

    function testDonationVaultCanUpdateExistingCampaignBalance() public {
        bytes32 campaignId = _createCampaign(ngo);
        address vault = makeAddr("donation vault");
        campaignManager.setDonationVault(vault);

        vm.prank(vault);
        campaignManager.addCampaignBalance(campaignId, 1 ether);
        assertEq(campaignManager.getCampaign(campaignId).balanceAmount, 1 ether);
    }

    function testDonationVaultCannotUpdateUnknownCampaignBalance() public {
        address vault = makeAddr("donation vault");
        campaignManager.setDonationVault(vault);

        vm.prank(vault);
        vm.expectRevert(CampaignManager.CampaignManager__InvalidCampaign.selector);
        campaignManager.addCampaignBalance(bytes32(uint256(99)), 1 ether);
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

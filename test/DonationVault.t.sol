// SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {NGORegistry} from "../src/NGORegistry.sol";
import {CampaignManager} from "../src/CampaignManager.sol";
import {DonationVault} from "../src/DonationVault.sol";

contract DonationVaultTest is Test {
    NGORegistry private ngoRegistry;
    CampaignManager private campaignManager;
    DonationVault private donationVault;

    address private ngo = address(0xBEEF);
    address private donor = address(0xCAFE);
    bytes32 private campaignId;
    uint256 private donationAmount = 1 ether;

    function setUp() public {
        ngoRegistry = new NGORegistry();
        campaignManager = new CampaignManager(address(ngoRegistry));
        donationVault = new DonationVault(address(campaignManager));
        campaignManager.setDonationVault(address(donationVault));

        vm.prank(ngo);
        ngoRegistry.registryNGO("Test NGO", ngo, bytes32(uint256(1)));
        vm.prank(ngo);
        ngoRegistry.setNGOVerficationOfInput(ngo);
        ngoRegistry.setFinalVerfication(ngo, NGORegistry.VerificationStatus.Success);
        ngoRegistry.setNGOActive(ngo);

        string memory campaignName = "Test campaign";
        bytes32 documentReference = bytes32(uint256(2));
        uint256 campaignStartingTime = block.timestamp + 1;
        uint256 campaignEndingTime = campaignStartingTime + 1 days;
        campaignId = keccak256(
            abi.encodePacked(
                campaignName,
                documentReference,
                donationAmount,
                campaignStartingTime,
                campaignEndingTime,
                block.timestamp
            )
        );

        vm.prank(ngo);
        campaignManager.createCampaign(
            campaignName, documentReference, donationAmount, campaignStartingTime, campaignEndingTime
        );
        vm.prank(ngo);
        campaignManager.setCampaignStatus(campaignId);
    }

    function testDonateTransfersAndRecordsPayment() public {
        vm.deal(donor, donationAmount);
        vm.prank(donor);
        donationVault.donate{value: donationAmount}(campaignId, donationAmount);

        assertEq(ngo.balance, donationAmount);
        assertEq(campaignManager.getCampaign(campaignId).balanceAmount, donationAmount);
        (,,,, uint256 donatedAmount,,) = donationVault.donationIdToInfo(donor);
        assertEq(donatedAmount, donationAmount);
    }

    function testDonateRejectsIncorrectValue() public {
        vm.deal(donor, donationAmount);
        vm.prank(donor);
        vm.expectRevert(DonationVault.DonationVault__InvalidDonation.selector);
        donationVault.donate{value: donationAmount - 1}(campaignId, donationAmount);

        assertEq(campaignManager.getCampaign(campaignId).balanceAmount, 0);
        assertEq(ngo.balance, 0);
    }

    function testOnlyDonationVaultCanUpdateCampaignBalance() public {
        vm.expectRevert(CampaignManager.CampaignManager__OnlyDonationVault.selector);
        campaignManager.addCampaignBalance(campaignId, donationAmount);

        assertEq(campaignManager.getCampaign(campaignId).balanceAmount, 0);
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {console2} from "forge-std/console2.sol";
import {NGORegistry} from "../src/NGORegistry.sol";
import {CampaignManager} from "../src/CampaignManager.sol";
import {DonationVault} from "../src/DonationVault.sol";

contract TestDonationVault is Test {
    NGORegistry private ngoRegistry;
    CampaignManager private campaignManager;
    DonationVault private donationVault;
    address private ngo = makeAddr("donation NGO");
    address private donor = makeAddr("donor");
    bytes32 private campaignId;
    uint256 private amount = 1 ether;
    uint256 private refund = 0.5 ether;

    function setUp() public {
        ngoRegistry = new NGORegistry();
        campaignManager = new CampaignManager(address(ngoRegistry));
        donationVault = new DonationVault(address(campaignManager));
        campaignManager.setDonationVault(address(donationVault));
        _registerAndActivateNGO();

        string memory name = "Donation campaign";
        bytes32 documentReference = bytes32(uint256(2));
        uint256 startTime = block.timestamp + 1;
        uint256 endTime = startTime + 1 days;
        campaignId = keccak256(abi.encodePacked(name, documentReference, amount, startTime, endTime, block.timestamp));

        vm.prank(ngo);
        campaignManager.createCampaign(name, documentReference, amount, startTime, endTime);
        vm.prank(ngo);
        campaignManager.setCampaignStatus(campaignId);
    }

    function testDonateTransfersETHAndUpdatesRecords() public {
        vm.deal(donor, amount);
        vm.prank(donor);
        donationVault.donate{value: amount}(campaignId, amount);

        assertEq(campaignManager.getCampaign(campaignId).balanceAmount, amount);
        (,,,, uint256 donatedAmount,,) = donationVault.donationIdToInfo(donor);
        assertEq(donatedAmount, amount);
    }

    function testDonateRevertsWhenValueDoesNotMatchAmount() public {
        vm.deal(donor, amount);
        vm.prank(donor);
        vm.expectRevert(DonationVault.DonationVault__InvalidDonation.selector);
        donationVault.donate{value: amount - 1}(campaignId, amount);

        assertEq(campaignManager.getCampaign(campaignId).balanceAmount, 0);
        assertEq(ngo.balance, 0);
    }

    function testDonateRejectsUnknownCampaign() public {
        vm.deal(donor, amount);
        vm.prank(donor);
        vm.expectRevert(DonationVault.DonationVault__InvalidDonation.selector);
        donationVault.donate{value: amount}(bytes32(uint256(99)), amount);
    }

    function testOnlyDonationVaultCanUpdateCampaignBalance() public {
        vm.expectRevert(CampaignManager.CampaignManager__OnlyDonationVault.selector);
        campaignManager.addCampaignBalance(campaignId, amount);
    }

    function _registerAndActivateNGO() private {
        vm.prank(ngo);
        ngoRegistry.registryNGO("Donation NGO", ngo, bytes32(uint256(1)));
        vm.prank(ngo);
        ngoRegistry.setNGOVerficationOfInput(ngo);
        ngoRegistry.setFinalVerfication(ngo, NGORegistry.VerificationStatus.Success);
        ngoRegistry.setNGOActive(ngo);
    }

    function testRequestToRefund() public {
        vm.deal(donor, amount);
        vm.startPrank(donor);
        donationVault.donate{value: amount}(campaignId, amount);
        donationVault.requestRefund(refund);
        vm.stopPrank();
    }

    function testRefundRevertsWhenRecipientRejectsETH() public {
        vm.deal(address(this), amount);
        donationVault.donate{value: amount}(campaignId, amount);

        vm.expectRevert(DonationVault.DonationVault__RefundFailed.selector);
        donationVault.requestRefund(refund);
    }

    receive() external payable {
        revert();
    }

    function testGetDonation() public {
        vm.deal(donor, amount);
        vm.prank(donor);
        donationVault.donate{value: amount}(campaignId, amount);
        donationVault.getDonation(campaignId);
    }

    function testGetcampaignRaised() public {
        vm.deal(donor, amount);
        vm.prank(donor);
        donationVault.donate{value: amount}(campaignId, amount);
        uint256 donationAmount = donationVault.getCampaignRaised(campaignId);
        assertEq(donationAmount, 1 ether);
    }
}

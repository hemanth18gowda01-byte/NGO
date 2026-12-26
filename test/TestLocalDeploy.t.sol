//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {DeployLocal} from "../script/DeployLocal.s.sol";
import {NGORegistry} from "../src/NGORegistry.sol";
import {CampaignManager} from "../src/CampaignManager.sol";
import {DonationVault} from "../src/DonationVault.sol";
import {FundAllocation} from "../src/FundAllocation.sol";
import {ResourceRegistry} from "../src/ResourceRegistry.sol";
import {VolunteerRegistry} from "../src/VolunteerRegistry.sol";

contract TestLocalDeploy is Test {
    NGORegistry public ngoRegistry;
    CampaignManager public campaignManager;
    DonationVault public donationVault;
    FundAllocation public fundAllocation;
    ResourceRegistry public resourceRegistry;
    VolunteerRegistry public volunteerRegistry;

    function setUp() public {
        DeployLocal deployer = new DeployLocal();
        (ngoRegistry, campaignManager, donationVault, fundAllocation, resourceRegistry, volunteerRegistry) =
            deployer.run();
    }

    function testDeployedAddressIsNotZero() public view {
        assert(address(ngoRegistry) != address(0));
        assert(address(campaignManager) != address(0));
        assert(address(donationVault) != address(0));
        assert(address(fundAllocation) != address(0));
        assert(address(resourceRegistry) != address(0));
        assert(address(volunteerRegistry) != address(0));
    }
}

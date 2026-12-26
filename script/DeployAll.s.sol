// SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Script} from "forge-std/Script.sol";
import {console2} from "forge-std/console2.sol";
import {NGORegistry} from "../src/NGORegistry.sol";
import {CampaignManager} from "../src/CampaignManager.sol";
import {DonationVault} from "../src/DonationVault.sol";
import {FundAllocation} from "../src/FundAllocation.sol";
import {ResourceRegistry} from "../src/ResourceRegistry.sol";
import {VolunteerRegistry} from "../src/VolunteerRegistry.sol";

contract DeployAll is Script {
    function run()
        external
        returns (NGORegistry, CampaignManager, DonationVault, FundAllocation, ResourceRegistry, VolunteerRegistry)
    {
        uint256 deployerPrivateKey = uint256(vm.envUint("PRIVATE_KEY"));

        vm.startBroadcast(deployerPrivateKey);

        NGORegistry ngoRegistry = new NGORegistry();
        CampaignManager campaignManager = new CampaignManager(address(ngoRegistry));
        DonationVault donationVault = new DonationVault(address(campaignManager));
        campaignManager.setDonationVault(address(donationVault));
        FundAllocation fundAllocation = new FundAllocation(address(campaignManager));
        ResourceRegistry resourceRegistry = new ResourceRegistry(address(ngoRegistry));
        VolunteerRegistry volunteerRegistry = new VolunteerRegistry(address(campaignManager));

        vm.stopBroadcast();

        console2.log("NGORegistry:", address(ngoRegistry));
        console2.log("CampaignManager:", address(campaignManager));
        console2.log("DonationVault:", address(donationVault));
        console2.log("FundAllocation:", address(fundAllocation));
        console2.log("ResourceRegistry:", address(resourceRegistry));
        console2.log("VolunteerRegistry:", address(volunteerRegistry));

        return (ngoRegistry, campaignManager, donationVault, fundAllocation, resourceRegistry, volunteerRegistry);
    }
}

//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {CampaignManager} from "./CampaignManager.sol";

contract VolunteerRegistry {
    CampaignManager public campaignManager;

    constructor(address _addressOfCampaignManager) {
        campaignManager = CampaignManager(_addressOfCampaignManager);
    }
}

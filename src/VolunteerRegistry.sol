//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {CampaignManager} from "./CampaignManager.sol";

contract VolunteerRegistry {
    CampaignManager public campaignManager;

    constructor(address _addressOfCampaignManager) {
        campaignManager = CampaignManager(_addressOfCampaignManager);
    }

    struct VolunteerInfo {
        address volunteerAddress;
        bytes32 volunteerId;
        bool registrationStatus;
    }

    struct OpportunityInfo {
        bytes32 opportunityId;
        address addressOfNGO;
        bytes32 description;
        uint256 requiredNumberOfParticipants;
        bool status;
    }

    function registerVolunteer() public {}
    function createOpportunity() public {}
    function joinOpportunity() public {}
    function verifyParticipation() public view returns (OpportunityInfo memory) {}
    function getVolunteer() public view returns (VolunteerInfo memory) {}
}

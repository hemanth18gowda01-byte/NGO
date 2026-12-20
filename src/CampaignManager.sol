//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {NGORegistry} from "./NGORegistry.sol";

contract CampaignManager {
    NGORegistry public ngoRegistry;

    struct CampaignInfo {
        bytes32 campaignId;
        address addressOfNGO;
        string campaignName;
        bytes32 description;
        uint256 targetedRevenue;
        uint256 campaignStartingTime;
        uint256 campaignEndingTime;
        uint256 campaignBlockTime;
    }

    mapping(bytes32 => CampaignInfo) public campainIdToInfo;

    function createCampaign(
        string memory _campaignName,
        bytes32 _documentReference,
        uint256 _targetedRevenue,
        uint256 _campaignStartingTime,
        uint256 _campaignEndingTime
    ) public {}

    function setCampaignStatus() public {}

    function updateCampaignMetadata(
        bytes32 _campaignId,
        uint256 _targetedRevenue,
        uint256 _campaignStartingTime,
        uint256 _campaignEndingTime
    ) public {
        campainIdToInfo[_campaignId].targetedRevenue = _targetedRevenue;
        campainIdToInfo[_campaignId].campaignStartingTime = _campaignStartingTime;
        campainIdToInfo[_campaignId].campaignEndingTime = _campaignEndingTime;
        campainIdToInfo[_campaignId].campaignBlockTime = block.timestamp;
    }

    function getCampaign(bytes32 _campaignId)
        public
        view
        returns (bytes32, address, string memory, bytes32, uint256, uint256, uint256, uint256)
    {
        return (
            campainIdToInfo[_campaignId].campaignId,
            campainIdToInfo[_campaignId].addressOfNGO,
            campainIdToInfo[_campaignId].campaignName,
            campainIdToInfo[_campaignId].description,
            campainIdToInfo[_campaignId].targetedRevenue,
            campainIdToInfo[_campaignId].campaignStartingTime,
            campainIdToInfo[_campaignId].campaignEndingTime,
            campainIdToInfo[_campaignId].campaignBlockTime
        );
    }
}

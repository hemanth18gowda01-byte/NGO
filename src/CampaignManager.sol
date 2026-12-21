//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {NGORegistry} from "./NGORegistry.sol";

contract CampaignManager {
    error CampaignManager___AlreadyInProcess();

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
        bool statusOfCampign;
        uint256 balanceAmount;
    }

    mapping(bytes32 => CampaignInfo) public campainIdToInfo;

    function createCampaign(
        string memory _campaignName,
        bytes32 _documentReference,
        uint256 _targetedRevenue,
        uint256 _campaignStartingTime,
        uint256 _campaignEndingTime
    ) public {
        (address ngoAddress,,,,,) = ngoRegistry.getNGO(msg.sender);
        if (ngoAddress == msg.sender) {
            bytes32 id = keccak256(
                abi.encodePacked(
                    _campaignName,
                    _documentReference,
                    _targetedRevenue,
                    _campaignStartingTime,
                    _campaignEndingTime,
                    block.timestamp
                )
            );
            campainIdToInfo[id] = CampaignInfo({
                campaignId: id,
                addressOfNGO: msg.sender,
                campaignName: _campaignName,
                description: _documentReference,
                targetedRevenue: _targetedRevenue,
                campaignStartingTime: _campaignStartingTime,
                campaignEndingTime: _campaignEndingTime,
                campaignBlockTime: block.timestamp,
                statusOfCampign: false,
                balanceAmount: 0
            });
        }
    }

    function setCampaignStatus(bytes32 _campaignId) public {
        if (!campainIdToInfo[_campaignId].statusOfCampign) {
            campainIdToInfo[_campaignId].statusOfCampign = true;
        } else {
            revert CampaignManager___AlreadyInProcess();
        }
    }

    function updateCampaignMetadata(
        bytes32 _campaignId,
        uint256 _targetedRevenue,
        uint256 _campaignStartingTime,
        uint256 _campaignEndingTime,
        bool _statusOfCampaign
    ) public {
        campainIdToInfo[_campaignId].targetedRevenue = _targetedRevenue;
        campainIdToInfo[_campaignId].campaignStartingTime = _campaignStartingTime;
        campainIdToInfo[_campaignId].campaignEndingTime = _campaignEndingTime;
        campainIdToInfo[_campaignId].campaignBlockTime = block.timestamp;
        campainIdToInfo[_campaignId].statusOfCampign = _statusOfCampaign;
    }

    function getCampaign(bytes32 _campaignId) public view returns (CampaignInfo memory) {
        return (campainIdToInfo[_campaignId]);
    }
}

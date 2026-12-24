//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {CampaignManager} from "./CampaignManager.sol";

contract DonationVault {
    error DonationVault__PaymentFailed();
    error DonationVault__InvalidDonation();
    error DonationVault__RefundFailed();

    CampaignManager public campaignManager;

    constructor(address _addressOfCampaignManager) {
        campaignManager = CampaignManager(_addressOfCampaignManager);
    }

    enum RefundStatus {
        Null,
        Success,
        Pending,
        Failed
    }

    struct DonationInfo {
        bytes32 donationId;
        bytes32 campaignId;
        address addressOfNGO;
        address donarAddress;
        uint256 donatedAmount;
        uint256 timestamp;
        RefundStatus refundStatus;
    }

    mapping(address => DonationInfo) public donationIdToInfo;

    function donate(bytes32 _campaignId, uint256 _amount) public payable {
        if (_amount == 0 || msg.value != _amount) revert DonationVault__InvalidDonation();

        CampaignManager.CampaignInfo memory campaign = campaignManager.getCampaign(_campaignId);
        if (campaign.campaignId == bytes32(0) || !campaign.statusOfCampign || campaign.addressOfNGO == address(0)) {
            revert DonationVault__InvalidDonation();
        }

        bytes32 id = keccak256(abi.encodePacked(_campaignId, _amount, block.timestamp));
        address addressOfNGOToDonate = campaign.addressOfNGO;
        campaignManager.addCampaignBalance(_campaignId, _amount);
        donationIdToInfo[msg.sender] = DonationInfo({
            donationId: id,
            campaignId: _campaignId,
            addressOfNGO: addressOfNGOToDonate,
            donarAddress: msg.sender,
            donatedAmount: _amount,
            timestamp: block.timestamp,
            refundStatus: RefundStatus.Null
        });
        (bool success,) = addressOfNGOToDonate.call{value: _amount}("");
        if (!success) {
            revert DonationVault__PaymentFailed();
        }
    }

    function requestRefund(uint256 _amount) public {
        donationIdToInfo[msg.sender].donatedAmount -= _amount;
        if (donationIdToInfo[msg.sender].donatedAmount > 0) {
            (bool success,) = msg.sender.call{value: _amount}("");
            if (!success) {
                revert DonationVault__RefundFailed();
            }
        }
    }

    function getDonation(bytes32 _campaignId) public view returns (CampaignManager.CampaignInfo memory) {
        return campaignManager.getCampaign(_campaignId);
    }

    function getCampaignRaised(bytes32 _campaignId) public view returns (uint256) {
        return campaignManager.getCampaign(_campaignId).balanceAmount;
    }
}

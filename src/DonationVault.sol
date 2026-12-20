//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

contract DonationVault {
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
        uint256 timestamp;
        RefundStatus refundStatus;
    }

    mapping(bytes32 => DonationInfo) public donationIdToInfo;

    function donate() public {}

    function requestRefund() public {}

    function getDonation() public {}

    function getCampaignRaised() public {}
}

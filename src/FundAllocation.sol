//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

contract FundAllocation {
    struct FundAllocationInfo {
        bytes32 allocationId;
        bytes32 campaignId;
        address addressOfNGO;
        address recipientWalletAddress;
        uint256 proposedAmount;
        string description;
        bytes32 documentReference;
        bool approvalStatus;
        bool releaseStatus;
    }

    mapping(bytes32 => FundAllocationInfo) public fundAllocationIdToInfo;

    function proposeAllocation() public {}

    function approveAllocation() public {}

    function rejectAllocation() public {}

    function releaseAllocation() public {}

    function getAllocation() public {}
}

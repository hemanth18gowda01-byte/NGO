//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {CampaignManager} from "./CampaignManager.sol";

contract FundAllocation {
    error FundAllocation__OnlyAdminCanChange();

    CampaignManager public campaignManager;

    constructor(address _addressOfCampaignManager) {
        campaignManager = CampaignManager(_addressOfCampaignManager);
    }

    enum FundAllocationStatus {
        Pending,
        Approved,
        Rejected,
        Released
    }

    struct FundAllocationInfo {
        bytes32 allocationId;
        bytes32 campaignId;
        address addressOfNGO;
        address recipientWalletAddress;
        uint256 proposedAmount;
        bytes32 documentReference;
        FundAllocationStatus fundAllocationStatus;
    }

    mapping(bytes32 => FundAllocationInfo) public fundAllocationIdToInfo;
    //propose allocation, approval allocation, reject allocation , release allocation , get allocation

    function proposeAllocation(
        bytes32 _campaignId,
        address _recipientWalletAddress,
        uint256 _proposedAmount,
        bytes32 _documentReference
    ) public {
        if (campaignManager.getCampaign(_campaignId).addressOfNGO == msg.sender) {
            bytes32 _allocationId = keccak256(
                abi.encodePacked(
                    _campaignId, _recipientWalletAddress, _proposedAmount, _documentReference, block.timestamp
                )
            );
            fundAllocationIdToInfo[_allocationId] = FundAllocationInfo({
                allocationId: _allocationId,
                campaignId: _campaignId,
                addressOfNGO: msg.sender,
                recipientWalletAddress: _recipientWalletAddress,
                proposedAmount: _proposedAmount,
                documentReference: _documentReference,
                fundAllocationStatus: FundAllocationStatus.Pending
            });
        } else {
            revert FundAllocation__OnlyAdminCanChange();
        }
    }

    function approveAllocation(bytes32 _allocationId) public {
        fundAllocationIdToInfo[_allocationId].fundAllocationStatus = FundAllocationStatus.Approved;
    }

    function rejectAllocation(bytes32 _allocationId) public {
        fundAllocationIdToInfo[_allocationId].fundAllocationStatus = FundAllocationStatus.Rejected;
    }

    function releaseAllocation(bytes32 _allocationId) public {
        fundAllocationIdToInfo[_allocationId].fundAllocationStatus = FundAllocationStatus.Released;
    }

    function getAllocation(bytes32 _allocationId)
        public
        view
        returns (bytes32, bytes32, address, address, uint256, bytes32, FundAllocationStatus)
    {
        return (
            fundAllocationIdToInfo[_allocationId].allocationId,
            fundAllocationIdToInfo[_allocationId].campaignId,
            fundAllocationIdToInfo[_allocationId].addressOfNGO,
            fundAllocationIdToInfo[_allocationId].recipientWalletAddress,
            fundAllocationIdToInfo[_allocationId].proposedAmount,
            fundAllocationIdToInfo[_allocationId].documentReference,
            fundAllocationIdToInfo[_allocationId].fundAllocationStatus
        );
    }
}

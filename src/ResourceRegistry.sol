//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {NGORegistry} from "./NGORegistry.sol";

contract ResourceRegistry {
    error ResourceRegistry__InvalidInput();

    NGORegistry public ngoRegistry;

    constructor(address _ngoRegistryAddress) {
        if (_ngoRegistryAddress == address(0)) revert ResourceRegistry__InvalidInput();
        ngoRegistry = NGORegistry(_ngoRegistryAddress);
    }

    struct ResourceStorage {
        bytes32 resourceId;
        address addressOfNGO;
        string nameOfResource;
        uint256 quantityOfResource;
        uint256 uintOfMeasurement;
        bool statusOfResource;
        bytes32 documentReference;
    }

    mapping(bytes32 => ResourceStorage) public resourceIdToInfo;

    function registerResource(
        string memory _nameOfResource,
        uint256 _quantityOfResource,
        uint256 _uintOfMeasurement,
        bytes32 _documentReference
    ) public {
        (address ngoAddress,,,,,) = ngoRegistry.getNGO(msg.sender);
        if (msg.sender == ngoAddress) {
            bytes32 id = keccak256(
                abi.encodePacked(
                    _nameOfResource, _quantityOfResource, _uintOfMeasurement, _documentReference, block.timestamp
                )
            );
            resourceIdToInfo[id] = ResourceStorage({
                resourceId: id,
                addressOfNGO: msg.sender,
                nameOfResource: _nameOfResource,
                quantityOfResource: _quantityOfResource,
                uintOfMeasurement: _uintOfMeasurement,
                statusOfResource: true,
                documentReference: _documentReference
            });
        } else {
            revert ResourceRegistry__InvalidInput();
        }
    }

    function updateResource(
        bytes32 resourceId,
        uint256 _quantityOfResource,
        uint256 _uintOfMeasurement,
        bool _statusOfResource,
        bytes32 _documentReference
    ) public {
        resourceIdToInfo[resourceId].quantityOfResource = _quantityOfResource;
        resourceIdToInfo[resourceId].uintOfMeasurement = _uintOfMeasurement;
        resourceIdToInfo[resourceId].statusOfResource = _statusOfResource;
        resourceIdToInfo[resourceId].documentReference = _documentReference;
    }

    //function transferResource() public {}

    function getResource(bytes32 _resourceId) public view returns (ResourceStorage memory) {
        return resourceIdToInfo[_resourceId];
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {NGORegistry} from "../src/NGORegistry.sol";
import {ResourceRegistry} from "../src/ResourceRegistry.sol";

contract TestResourceRegistry is Test {
    NGORegistry private ngoRegistry;
    ResourceRegistry private resourceRegistry;
    address private ngo = makeAddr("resource NGO");

    function setUp() public {
        ngoRegistry = new NGORegistry();
        resourceRegistry = new ResourceRegistry(address(ngoRegistry));

        vm.prank(ngo);
        ngoRegistry.registryNGO("Resource NGO", ngo, bytes32(uint256(1)));
    }

    function testNGOCanRegisterResource() public {
        bytes32 documentReference = bytes32(uint256(2));
        vm.prank(ngo);
        resourceRegistry.registerResource("Drinking water", 100, 1, documentReference);

        bytes32 resourceId =
            keccak256(abi.encodePacked("Drinking water", uint256(100), uint256(1), documentReference, block.timestamp));
        ResourceRegistry.ResourceStorage memory resource = resourceRegistry.getResource(resourceId);

        assertEq(resource.resourceId, resourceId);
        assertEq(resource.addressOfNGO, ngo);
        assertEq(resource.nameOfResource, "Drinking water");
        assertEq(resource.quantityOfResource, 100);
        assertTrue(resource.statusOfResource);
    }

    function testConstructorRejectsZeroNGORegistry() public {
        vm.expectRevert(ResourceRegistry.ResourceRegistry__InvalidInput.selector);
        new ResourceRegistry(address(0));
    }

    function testUnregisteredAccountCannotRegisterResource() public {
        vm.prank(makeAddr("unregistered"));
        vm.expectRevert(ResourceRegistry.ResourceRegistry__InvalidInput.selector);
        resourceRegistry.registerResource("Drinking water", 100, 1, bytes32(uint256(2)));
    }

    function testResourceCanBeUpdated() public {
        bytes32 documentReference = bytes32(uint256(2));
        vm.prank(ngo);
        resourceRegistry.registerResource("Drinking water", 100, 1, documentReference);
        bytes32 resourceId =
            keccak256(abi.encodePacked("Drinking water", uint256(100), uint256(1), documentReference, block.timestamp));

        resourceRegistry.updateResource(resourceId, 50, 2, false, bytes32(uint256(3)));
        ResourceRegistry.ResourceStorage memory resource = resourceRegistry.getResource(resourceId);

        assertEq(resource.quantityOfResource, 50);
        assertEq(resource.uintOfMeasurement, 2);
        assertFalse(resource.statusOfResource);
        assertEq(resource.documentReference, bytes32(uint256(3)));
    }
}

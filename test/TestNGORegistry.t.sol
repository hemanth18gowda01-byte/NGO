//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {NGORegistry} from "../src/NGORegistry.sol";

contract TestNGORegistry is Test {
    NGORegistry public ngoRegistry;

    function setUp() public {
        vm.prank(msg.sender);
        ngoRegistry = new NGORegistry();
    }

    function testRegistryNGO() public {
        string memory nameOfNgo = "NGO";
        address addressOfNgo = makeAddr("NGO");
        bytes32 documentReference = bytes32("NGO");

        ngoRegistry.registryNGO(nameOfNgo, addressOfNgo, documentReference);
    }

    function testUpdateRegistryNGO() public {
        string memory nameOfNgo = "NGO";
        address addressOfNgo = makeAddr("NGO");
        bytes32 documentReference = bytes32("NGO");

        ngoRegistry.registryNGO(nameOfNgo, addressOfNgo, documentReference);
        vm.prank(addressOfNgo);
        ngoRegistry.updateRegistryNGO("NGOanimal", bytes32("NGOanimal"), addressOfNgo);
    }

    function testSetNGOVerficationOfInput() public {
        string memory nameOfNgo = "NGO";
        address addressOfNgo = makeAddr("NGO");
        bytes32 documentReference = bytes32("NGO");

        ngoRegistry.registryNGO(nameOfNgo, addressOfNgo, documentReference);

        ngoRegistry.setNGOVerficationOfInput(addressOfNgo);
    }

    function testsetFinalVerfication() public {
        string memory nameOfNgo = "NGO";
        address addressOfNgo = makeAddr("NGO");
        bytes32 documentReference = bytes32("NGO");

        ngoRegistry.registryNGO(nameOfNgo, addressOfNgo, documentReference);

        vm.prank(msg.sender);
        ngoRegistry.setFinalVerfication(addressOfNgo, NGORegistry.VerificationStatus.Success);
    }

    function testSetNGOActive() public {
        string memory nameOfNgo = "NGO";
        address addressOfNgo = makeAddr("NGO");
        bytes32 documentReference = bytes32("NGO");

        ngoRegistry.registryNGO(nameOfNgo, addressOfNgo, documentReference);

        vm.prank(msg.sender);
        ngoRegistry.setNGOActive(addressOfNgo);
    }

    function testGetNGO() public {
        string memory nameOfNgo = "NGO";
        address addressOfNgo = makeAddr("NGO");
        bytes32 documentReference = bytes32("NGO");

        ngoRegistry.registryNGO(nameOfNgo, addressOfNgo, documentReference);
        ngoRegistry.getNGO(addressOfNgo);
    }
}

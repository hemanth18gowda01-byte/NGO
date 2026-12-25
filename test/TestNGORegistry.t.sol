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

    function testIsVerifiedNGO() public {
        string memory nameOfNgo = "NGO";
        address addressOfNgo = makeAddr("NGO");
        bytes32 documentReference = bytes32("NGO");

        ngoRegistry.registryNGO(nameOfNgo, addressOfNgo, documentReference);
        ngoRegistry.isVerifiedNGO(addressOfNgo);
    }

    function testSetNGOVerficationOfInput2() public {
        string memory nameOfNgo = "NGO";
        address addressOfNgo = makeAddr("NGO");
        bytes32 documentReference = bytes32(0);
        vm.expectRevert(NGORegistry.NGOregistry__InvalidInputs.selector);
        ngoRegistry.registryNGO(nameOfNgo, addressOfNgo, documentReference);

        ngoRegistry.setNGOVerficationOfInput(addressOfNgo);
        (,,, NGORegistry.VerificationStatus status,,) = ngoRegistry.getNGO(addressOfNgo);
        assert(status == NGORegistry.VerificationStatus.Rejected);
    }

    function testRevertInRegistryNGO() public {
        string memory nameOfNgo = "NGO";
        address addressOfNgo = makeAddr("NGO");
        bytes32 documentReference = bytes32(0);

        vm.expectRevert(NGORegistry.NGOregistry__InvalidInputs.selector);
        ngoRegistry.registryNGO(nameOfNgo, addressOfNgo, documentReference);
    }

    function testRevertInUpdateNGO() public {
        string memory nameOfNgo = "NGO";
        address addressOfNgo = makeAddr("NGO");
        bytes32 documentReference = bytes32("NGO");

        ngoRegistry.registryNGO(nameOfNgo, addressOfNgo, documentReference);
        vm.prank(addressOfNgo);
        vm.expectRevert(NGORegistry.NGOregistry__InvalidInputs.selector);

        ngoRegistry.updateRegistryNGO("NGOanimal", bytes32(0), addressOfNgo);
    }

    function testTransferGovernment() public {
        vm.prank(msg.sender);
        address govr = makeAddr("government");
        ngoRegistry.transferGovernment(govr);
    }

    function testRevertInTransferGovernment() public {
        address govr2 = makeAddr("government");
        address govr1 = makeAddr("msg.sender");
        vm.prank(msg.sender);
        vm.expectRevert(NGORegistry.NGOregistry__InvalidInputs.selector);
        ngoRegistry.transferGovernment(address(0));
        vm.prank(govr1);
        vm.expectRevert(NGORegistry.NGOregistry__OnlyGovernment.selector);
        ngoRegistry.transferGovernment(govr2);
    }
}

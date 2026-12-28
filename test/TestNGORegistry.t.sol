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

    function testVerificationRejectsRecordWithClearedDocumentReference() public {
        address addressOfNgo = makeAddr("NGO with cleared document");
        ngoRegistry.registryNGO("NGO", addressOfNgo, bytes32("NGO"));

        bytes32 registrySlot = keccak256(abi.encode(addressOfNgo, uint256(1)));
        vm.store(address(ngoRegistry), bytes32(uint256(registrySlot) + 2), bytes32(0));

        bytes32 documentReference = ngoRegistry.setNGOVerficationOfInput(addressOfNgo);
        (,,, NGORegistry.VerificationStatus status,,) = ngoRegistry.getNGO(addressOfNgo);

        assertEq(documentReference, bytes32(0));
        assertEq(uint256(status), uint256(NGORegistry.VerificationStatus.Rejected));
    }

    function testVerificationRejectsRecordAlreadyPending() public {
        address addressOfNgo = makeAddr("already pending NGO");
        ngoRegistry.registryNGO("NGO", addressOfNgo, bytes32("NGO"));
        ngoRegistry.setNGOVerficationOfInput(addressOfNgo);

        ngoRegistry.setNGOVerficationOfInput(addressOfNgo);
        (,,, NGORegistry.VerificationStatus status,,) = ngoRegistry.getNGO(addressOfNgo);

        assertEq(uint256(status), uint256(NGORegistry.VerificationStatus.Rejected));
    }

    function testVerificationRejectsAlreadyActiveNGO() public {
        address addressOfNgo = makeAddr("active NGO");
        ngoRegistry.registryNGO("NGO", addressOfNgo, bytes32("NGO"));
        ngoRegistry.setNGOVerficationOfInput(addressOfNgo);
        address government = ngoRegistry.governmentAddress();
        vm.prank(government);
        ngoRegistry.setFinalVerfication(addressOfNgo, NGORegistry.VerificationStatus.Success);
        vm.prank(government);
        ngoRegistry.setNGOActive(addressOfNgo);

        bytes32 registrySlot = keccak256(abi.encode(addressOfNgo, uint256(1)));
        vm.store(address(ngoRegistry), bytes32(uint256(registrySlot) + 3), bytes32(uint256(1) << 8));

        ngoRegistry.setNGOVerficationOfInput(addressOfNgo);
        (,,, NGORegistry.VerificationStatus status, bool active,) = ngoRegistry.getNGO(addressOfNgo);

        assertEq(uint256(status), uint256(NGORegistry.VerificationStatus.Rejected));
        assertTrue(active);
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

    function testOnlyNGOCannotBeBypassedWhenUpdatingAnotherRecord() public {
        address addressOfNgo = makeAddr("registered NGO");
        ngoRegistry.registryNGO("NGO", addressOfNgo, bytes32("NGO"));

        vm.prank(makeAddr("impostor"));
        vm.expectRevert(NGORegistry.NGOregistry__OnlyNGO.selector);
        ngoRegistry.updateRegistryNGO("Changed NGO", bytes32("changed"), addressOfNgo);
    }

    function testOnlyGovernmentCannotBeBypassedForFinalVerification() public {
        address addressOfNgo = makeAddr("pending NGO");
        ngoRegistry.registryNGO("NGO", addressOfNgo, bytes32("NGO"));
        ngoRegistry.setNGOVerficationOfInput(addressOfNgo);

        vm.prank(makeAddr("impostor government"));
        (bool success, bytes memory revertData) = address(ngoRegistry)
            .call(
                abi.encodeWithSelector(
                    NGORegistry.setFinalVerfication.selector, addressOfNgo, NGORegistry.VerificationStatus.Success
                )
            );
        assertFalse(success);
        assertEq(revertData, abi.encodeWithSelector(NGORegistry.NGOregistry__OnlyGovernment.selector));
    }
}

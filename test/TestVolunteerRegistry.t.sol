// SPDX-License-Identifier: MIT
pragma solidity ^0.8.35;

import {Test} from "forge-std/Test.sol";
import {NGORegistry} from "../src/NGORegistry.sol";
import {CampaignManager} from "../src/CampaignManager.sol";
import {VolunteerRegistry} from "../src/VolunteerRegistry.sol";

contract TestVolunteerRegistry is Test {
    NGORegistry private ngoRegistry;
    CampaignManager private campaignManager;
    VolunteerRegistry private volunteerRegistry;
    address private ngo = makeAddr("volunteer NGO");
    address private volunteer = makeAddr("volunteer");

    function setUp() public {
        ngoRegistry = new NGORegistry();
        campaignManager = new CampaignManager(address(ngoRegistry));
        volunteerRegistry = new VolunteerRegistry(address(campaignManager));
    }

    function testVolunteerCanRegisterAndRetrieveProfile() public {
        vm.prank(volunteer);
        volunteerRegistry.registerVolunteer();

        vm.prank(volunteer);
        VolunteerRegistry.VolunteerInfo memory info = volunteerRegistry.getVolunteer();
        assertEq(info.volunteerAddress, volunteer);
        assertTrue(info.registrationStatus);
        assertTrue(info.volunteerId != bytes32(0));
    }

    function testGetVolunteerByAddressAndUnknownOpportunity() public {
        vm.prank(volunteer);
        volunteerRegistry.registerVolunteer();

        VolunteerRegistry.VolunteerInfo memory info = volunteerRegistry.getVolunteer(volunteer);
        assertEq(info.volunteerAddress, volunteer);
        assertTrue(info.registrationStatus);

        VolunteerRegistry.OpportunityInfo memory opportunity = volunteerRegistry.getOpportunity(bytes32(uint256(99)));
        assertEq(opportunity.opportunityId, bytes32(0));
        assertFalse(opportunity.status);
        assertFalse(volunteerRegistry.hasConfirmedParticipation(bytes32(uint256(99)), volunteer));
    }

    function testVolunteerWithoutJoinedOpportunitiesGetsEmptyResult() public {
        vm.prank(volunteer);
        VolunteerRegistry.OpportunityInfo memory opportunity = volunteerRegistry.verifyParticipation();

        assertEq(opportunity.opportunityId, bytes32(0));
        assertEq(opportunity.addressOfNGO, address(0));
        assertFalse(opportunity.status);
    }

    function testVolunteerCannotRegisterTwice() public {
        vm.prank(volunteer);
        volunteerRegistry.registerVolunteer();

        vm.prank(volunteer);
        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__AlreadyRegistered.selector);
        volunteerRegistry.registerVolunteer();
    }

    function testOnlyRegisteredNGOCanCreateOpportunity() public {
        vm.prank(ngo);
        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__OnlyNGO.selector);
        volunteerRegistry.createOpportunity(bytes32(uint256(1)), 2);
    }

    function testOnlyRegisteredNGOCannotReadParticipationCount() public {
        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__OnlyNGO.selector);
        volunteerRegistry.verifyParticipation(bytes32(uint256(1)));
    }

    function testCreateOpportunityRejectsEmptyDescriptionAndParticipantCount() public {
        volunteerRegistry.setNGOStatus(ngo, true);

        vm.prank(ngo);
        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__InvalidInput.selector);
        volunteerRegistry.createOpportunity(bytes32(0), 2);

        vm.prank(ngo);
        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__InvalidInput.selector);
        volunteerRegistry.createOpportunity(bytes32(uint256(1)), 0);
    }

    function testSetNGOStatusRejectsZeroAddress() public {
        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__InvalidInput.selector);
        volunteerRegistry.setNGOStatus(address(0), true);
    }

    function testRegisteredVolunteerCanJoinOpportunityAndGovernmentCanVerify() public {
        volunteerRegistry.setNGOStatus(ngo, true);
        vm.prank(ngo);
        bytes32 opportunityId = volunteerRegistry.createOpportunity(bytes32(uint256(1)), 2);

        vm.prank(volunteer);
        volunteerRegistry.registerVolunteer();
        vm.prank(volunteer);
        volunteerRegistry.joinOpportunity(opportunityId);

        vm.prank(volunteer);
        VolunteerRegistry.OpportunityInfo memory joinedOpportunity = volunteerRegistry.verifyParticipation();
        assertEq(joinedOpportunity.opportunityId, opportunityId);
        assertTrue(volunteerRegistry.joinedOpportunity(opportunityId, volunteer));

        volunteerRegistry.verifyParticipation(opportunityId, volunteer);
        assertTrue(volunteerRegistry.hasConfirmedParticipation(opportunityId, volunteer));

        vm.prank(ngo);
        assertEq(volunteerRegistry.verifyParticipation(opportunityId), 1);
    }

    function testVolunteerCannotJoinUnknownOpportunityOrJoinTwice() public {
        volunteerRegistry.setNGOStatus(ngo, true);
        vm.prank(ngo);
        bytes32 opportunityId = volunteerRegistry.createOpportunity(bytes32(uint256(1)), 1);
        vm.prank(volunteer);
        volunteerRegistry.registerVolunteer();

        vm.prank(volunteer);
        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__InvalidInput.selector);
        volunteerRegistry.joinOpportunity(bytes32(uint256(99)));

        vm.prank(volunteer);
        volunteerRegistry.joinOpportunity(opportunityId);
        vm.prank(volunteer);
        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__AlreadyJoined.selector);
        volunteerRegistry.joinOpportunity(opportunityId);
    }

    function testOnlyGovernmentCanVerifyAndVerificationRequiresJoinedVolunteer() public {
        volunteerRegistry.setNGOStatus(ngo, true);
        vm.prank(ngo);
        bytes32 opportunityId = volunteerRegistry.createOpportunity(bytes32(uint256(1)), 1);

        vm.prank(ngo);
        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__OnlyGovernment.selector);
        volunteerRegistry.verifyParticipation(opportunityId, volunteer);

        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__InvalidInput.selector);
        volunteerRegistry.verifyParticipation(opportunityId, volunteer);
    }

    function testNGOCanReadZeroConfirmedParticipantsAndOtherNGOCannotReadCount() public {
        address otherNGO = makeAddr("other NGO");
        volunteerRegistry.setNGOStatus(ngo, true);
        volunteerRegistry.setNGOStatus(otherNGO, true);
        vm.prank(ngo);
        bytes32 opportunityId = volunteerRegistry.createOpportunity(bytes32(uint256(1)), 1);

        vm.prank(ngo);
        assertEq(volunteerRegistry.verifyParticipation(opportunityId), 0);

        vm.prank(otherNGO);
        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__OnlyNGO.selector);
        volunteerRegistry.verifyParticipation(opportunityId);
    }

    function testUnregisteredVolunteerCannotJoinOpportunity() public {
        volunteerRegistry.setNGOStatus(ngo, true);
        vm.prank(ngo);
        bytes32 opportunityId = volunteerRegistry.createOpportunity(bytes32(uint256(1)), 2);

        vm.prank(volunteer);
        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__NotRegistered.selector);
        volunteerRegistry.joinOpportunity(opportunityId);
    }

    function testOnlyGovernmentCanSetNGOStatus() public {
        vm.prank(ngo);
        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__OnlyGovernment.selector);
        volunteerRegistry.setNGOStatus(ngo, true);
    }

    function testTransferGovernmentRejectsZeroAddressAndUnauthorizedCaller() public {
        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__InvalidInput.selector);
        volunteerRegistry.transferGovernment(address(0));

        vm.prank(ngo);
        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__OnlyGovernment.selector);
        volunteerRegistry.transferGovernment(makeAddr("new government"));
    }

    function testSetNGO() public {
        address gov = volunteerRegistry.getGovernment();
        vm.prank(gov);
        volunteerRegistry.setNGOStatus(ngo, false);
    }

    function testTransferGovernment() public {
        address gov = volunteerRegistry.getGovernment();
        vm.startPrank(gov);
        volunteerRegistry.transferGovernment(msg.sender);
        address govern = volunteerRegistry.getGovernment();
        assertEq(govern, msg.sender);
        vm.stopPrank();
    }
}

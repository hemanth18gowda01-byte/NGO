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

    function testVolunteerCannotRegisterTwice() public {
        vm.prank(volunteer);
        volunteerRegistry.registerVolunteer();

        vm.prank(volunteer);
        vm.expectRevert(VolunteerRegistry.VolunteerRegistry__AlreadyRegistered.selector);
        volunteerRegistry.registerVolunteer();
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

    function testSetNGO() public{
        address gov = volunteerRegistry.getGovernment();
        vm.prank(gov);
        volunteerRegistry.setNGOStatus(ngo,false);
    }

    function testTransferGovernment() public {
        address gov = volunteerRegistry.getGovernment();
        vm.startPrank(gov);
        volunteerRegistry.transferGovernment(msg.sender);
        address govern = volunteerRegistry.getGovernment();
        assertEq(govern,msg.sender);
        vm.stopPrank();
    }
}

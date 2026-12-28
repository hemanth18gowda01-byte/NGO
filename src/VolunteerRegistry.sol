//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

import {CampaignManager} from "./CampaignManager.sol";
import {console2} from "forge-std/console2.sol";

contract VolunteerRegistry {
    error VolunteerRegistry__InvalidInput();
    error VolunteerRegistry__AlreadyRegistered();
    error VolunteerRegistry__NotRegistered();
    error VolunteerRegistry__OnlyGovernment();
    error VolunteerRegistry__OnlyNGO();
    error VolunteerRegistry__AlreadyJoined();

    CampaignManager public campaignManager;
    address public governmentAddress;

    mapping(address => bool) public registeredNGOs;

    constructor(address _addressOfCampaignManager) {
        campaignManager = CampaignManager(_addressOfCampaignManager);
        governmentAddress = msg.sender;
    }

    modifier onlyGovernment() {
        if (msg.sender != governmentAddress) revert VolunteerRegistry__OnlyGovernment();
        _;
    }

    modifier onlyNGO() {
        if (!registeredNGOs[msg.sender]) revert VolunteerRegistry__OnlyNGO();
        _;
    }

    struct VolunteerInfo {
        address volunteerAddress;
        bytes32 volunteerId;
        bool registrationStatus;
    }

    struct OpportunityInfo {
        bytes32 opportunityId;
        address addressOfNGO;
        bytes32 description;
        uint256 requiredNumberOfParticipants;
        bool status;
    }

    mapping(address => VolunteerInfo) public addressToVolunteer;
    mapping(bytes32 => OpportunityInfo) public opportunityIdToInfo;
    mapping(bytes32 => mapping(address => bool)) public participationConfirmed;
    mapping(bytes32 => mapping(address => bool)) public joinedOpportunity;
    mapping(address => bytes32[]) public volunteerOpportunities;
    mapping(bytes32 => address[]) public opportunityParticipants;
    bytes32[] public opportunityIds;

    function setNGOStatus(address _ngoAddress, bool _active) public onlyGovernment {
        if (_ngoAddress == address(0)) revert VolunteerRegistry__InvalidInput();
        registeredNGOs[_ngoAddress] = _active;
    }

    function transferGovernment(address _newGovernmentAddress) public onlyGovernment {
        if (_newGovernmentAddress == address(0)) revert VolunteerRegistry__InvalidInput();
        governmentAddress = _newGovernmentAddress;
    }

    function registerVolunteer() public {
        if (addressToVolunteer[msg.sender].volunteerAddress != address(0)) {
            revert VolunteerRegistry__AlreadyRegistered();
        }

        bytes32 volunteerId = keccak256(abi.encodePacked(msg.sender, block.timestamp));
        addressToVolunteer[msg.sender] =
            VolunteerInfo({volunteerAddress: msg.sender, volunteerId: volunteerId, registrationStatus: true});
    }

    function createOpportunity(bytes32 _description, uint256 _requiredNumberOfParticipants)
        public
        onlyNGO
        returns (bytes32)
    {
        if (_description == bytes32(0) || _requiredNumberOfParticipants == 0) {
            revert VolunteerRegistry__InvalidInput();
        }

        bytes32 opportunityId =
            keccak256(abi.encodePacked(msg.sender, _description, block.timestamp, opportunityIds.length));
        opportunityIdToInfo[opportunityId] = OpportunityInfo({
            opportunityId: opportunityId,
            addressOfNGO: msg.sender,
            description: _description,
            requiredNumberOfParticipants: _requiredNumberOfParticipants,
            status: true
        });
        opportunityIds.push(opportunityId);
        return opportunityId;
    }

    function joinOpportunity(bytes32 _opportunityId) public {
        VolunteerInfo storage volunteer = addressToVolunteer[msg.sender];
        if (volunteer.volunteerAddress == address(0) || !volunteer.registrationStatus) {
            revert VolunteerRegistry__NotRegistered();
        }
        OpportunityInfo storage opportunity = opportunityIdToInfo[_opportunityId];
        if (opportunity.opportunityId == bytes32(0) || !opportunity.status) {
            revert VolunteerRegistry__InvalidInput();
        }
        if (joinedOpportunity[_opportunityId][msg.sender]) {
            revert VolunteerRegistry__AlreadyJoined();
        }

        joinedOpportunity[_opportunityId][msg.sender] = true;
        volunteerOpportunities[msg.sender].push(_opportunityId);
        opportunityParticipants[_opportunityId].push(msg.sender);
    }

    function verifyParticipation(bytes32 _opportunityId, address _volunteerAddress) public onlyGovernment {
        if (!joinedOpportunity[_opportunityId][_volunteerAddress]) {
            revert VolunteerRegistry__InvalidInput();
        }
        participationConfirmed[_opportunityId][_volunteerAddress] = true;
    }

    function verifyParticipation(bytes32 _opportunityId) public view onlyNGO returns (uint256) {
        OpportunityInfo storage opportunity = opportunityIdToInfo[_opportunityId];
        if (opportunity.addressOfNGO != msg.sender) revert VolunteerRegistry__OnlyNGO();

        uint256 count;
        address[] storage participants = opportunityParticipants[_opportunityId];
        for (uint256 i = 0; i < participants.length; i++) {
            if (participationConfirmed[_opportunityId][participants[i]]) count++;
        }
        return count;
    }

    function verifyParticipation() public view returns (OpportunityInfo memory) {
        bytes32[] storage opportunities = volunteerOpportunities[msg.sender];
        if (opportunities.length == 0) return OpportunityInfo(bytes32(0), address(0), bytes32(0), 0, false);
        return opportunityIdToInfo[opportunities[opportunities.length - 1]];
    }

    function hasConfirmedParticipation(bytes32 _opportunityId, address _volunteerAddress) public view returns (bool) {
        return participationConfirmed[_opportunityId][_volunteerAddress];
    }

    function getVolunteer(address _volunteerAddress) public view returns (VolunteerInfo memory) {
        return addressToVolunteer[_volunteerAddress];
    }

    function getVolunteer() public view returns (VolunteerInfo memory) {
        return addressToVolunteer[msg.sender];
    }

    function getOpportunity(bytes32 _opportunityId) public view returns (OpportunityInfo memory) {
        return opportunityIdToInfo[_opportunityId];
    }

    function getGovernment() public view returns (address) {
        return governmentAddress;
    }
}

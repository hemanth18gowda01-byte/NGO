//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

contract NGORegistry {
    error NGOregistry__InvalidInputs();
    error NGOregistry__OnlyGovernment();
    error NGOregistry__OnlyNGO();

    address public governmentAddress;

    constructor() {
        governmentAddress = msg.sender;
    }

    modifier onlyGovernment() {
        if (msg.sender != governmentAddress) revert NGOregistry__OnlyGovernment();
        _;
    }

    modifier onlyNGO(address _addressOfNGO) {
        if (msg.sender != _addressOfNGO) revert NGOregistry__OnlyNGO();
        _;
    }

    function transferGovernment(address _newGovernmentAddress) public onlyGovernment {
        if (_newGovernmentAddress == address(0)) revert NGOregistry__InvalidInputs();
        governmentAddress = _newGovernmentAddress;
    }

    enum VerificationStatus {
        Null,
        Success,
        Pending,
        Rejected
    }

    struct Registry {
        address addressOfNGO;
        string nameOfNGO;
        bytes32 documentReference;
        VerificationStatus verificationStatus;
        bool activeStatus;
        uint256 blockTime;
    }

    mapping(address => Registry) public addressToRegistry;

    function registryNGO(string memory _addressOfUser, address _addressOfNGO, bytes32 _documentReference) public {
        if (_addressOfNGO != address(0) && _documentReference != bytes32(0)) {
            addressToRegistry[_addressOfNGO] = Registry({
                addressOfNGO: _addressOfNGO,
                nameOfNGO: _addressOfUser,
                documentReference: _documentReference,
                verificationStatus: VerificationStatus.Null,
                activeStatus: false,
                blockTime: block.timestamp
            });
            
        } else {
            revert NGOregistry__InvalidInputs();
        }
    }

    function updateRegistryNGO(string memory _nameOfNGO, bytes32 _documentReference, address _addressOfNGO)
        public
        onlyNGO(_addressOfNGO)
    {
        if (_addressOfNGO != address(0) && _documentReference != bytes32(0)) {
            addressToRegistry[_addressOfNGO] = Registry({
                addressOfNGO: _addressOfNGO,
                nameOfNGO: _nameOfNGO,
                documentReference: _documentReference,
                verificationStatus: VerificationStatus.Null,
                activeStatus: false,
                blockTime: block.timestamp
            });
        } else {
            revert NGOregistry__InvalidInputs();
        }
    }

    function setNGOVerficationOfInput(address _addressOfNGO) public returns (bytes32) {
        bool verifiedSuccess = _stepOneVerificationOfNGO(_addressOfNGO);
        if (verifiedSuccess) {
            addressToRegistry[_addressOfNGO].verificationStatus = VerificationStatus.Pending;
        } else {
            addressToRegistry[_addressOfNGO].verificationStatus = VerificationStatus.Rejected;
        }
        return addressToRegistry[_addressOfNGO].documentReference;
    }

    function setFinalVerfication(address _addressOfNGO, VerificationStatus _verificationStatus)
        external
        onlyGovernment
    {
        if (addressToRegistry[_addressOfNGO].verificationStatus == VerificationStatus.Pending) {
            addressToRegistry[_addressOfNGO].verificationStatus = _verificationStatus;
        }
    }

    function setNGOActive(address _addressOfNGO) public onlyGovernment {
        if (addressToRegistry[_addressOfNGO].verificationStatus == VerificationStatus.Success) {
            if (!addressToRegistry[_addressOfNGO].activeStatus) {
                addressToRegistry[_addressOfNGO].activeStatus = true;
            }
        }
    }

    function getNGO(address _addressOfNGO)
        public
        view
        returns (address, string memory, bytes32, VerificationStatus, bool, uint256)
    {
        return (
            addressToRegistry[_addressOfNGO].addressOfNGO,
            addressToRegistry[_addressOfNGO].nameOfNGO,
            addressToRegistry[_addressOfNGO].documentReference,
            addressToRegistry[_addressOfNGO].verificationStatus,
            addressToRegistry[_addressOfNGO].activeStatus,
            addressToRegistry[_addressOfNGO].blockTime
        );
    }

    function isVerifiedNGO(address _addressOfNGO) public view returns (bool) {
        return addressToRegistry[_addressOfNGO].activeStatus;
    }

    function _stepOneVerificationOfNGO(address _addressOfNGO) internal view returns (bool) {
        if (addressToRegistry[_addressOfNGO].addressOfNGO == address(0)) {
            return false;
        }
        if (addressToRegistry[_addressOfNGO].documentReference == bytes32(0)) {
            return false;
        }
        if (addressToRegistry[_addressOfNGO].verificationStatus != VerificationStatus.Null) {
            return false;
        }
        if (addressToRegistry[_addressOfNGO].activeStatus == true) {
            return false;
        }
        return true;
    }
}

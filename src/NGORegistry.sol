//SPDX-License-Identifier:MIT
pragma solidity ^0.8.35;

contract NGORegistry {
    error InvalidInputs();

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

    mapping(string => Registry) public nameToRegistry;

    function registryNGO(string memory _nameOfNGO, address _addressOfNGO, bytes32 _documentReference) public {
        if (_addressOfNGO != address(0) && _documentReference != bytes32(0)) {
            nameToRegistry[_nameOfNGO] = Registry({
                addressOfNGO: _addressOfNGO,
                nameOfNGO: _nameOfNGO,
                documentReference: _documentReference,
                verificationStatus: VerificationStatus.Null,
                activeStatus: false,
                blockTime: block.timestamp
            });
        } else {
            revert InvalidInputs();
        }
    }

    function updateRegistryNGO(string memory _nameOfNGO, bytes32 _documentReference, address _addressOfNGO) public {
        if (_addressOfNGO != address(0) && _documentReference != bytes32(0)) {
            nameToRegistry[_nameOfNGO] = Registry({
                addressOfNGO: _addressOfNGO,
                nameOfNGO: _nameOfNGO,
                documentReference: _documentReference,
                verificationStatus: VerificationStatus.Null,
                activeStatus: false,
                blockTime: block.timestamp
            });
        } else {
            revert InvalidInputs();
        }
    }

    function setNGOVerficationOfInput(string memory _nameOfNGO) public returns (bytes32) {
        bool verifiedSuccess = _stepOneVerificationOfNGO(_nameOfNGO);
        if (verifiedSuccess) {
            nameToRegistry[_nameOfNGO].verificationStatus = VerificationStatus.Pending;
        } else {
            nameToRegistry[_nameOfNGO].verificationStatus = VerificationStatus.Rejected;
        }
        return nameToRegistry[_nameOfNGO].documentReference;
    }

    function setFinalVerfication(string memory _nameOfNGO, VerificationStatus _verificationStatus) external {
        if (nameToRegistry[_nameOfNGO].verificationStatus == VerificationStatus.Pending) {
            nameToRegistry[_nameOfNGO].verificationStatus = _verificationStatus;
        }
    }

    function setNGOActive(string memory _nameOfNGO) public {
        if (nameToRegistry[_nameOfNGO].verificationStatus == VerificationStatus.Success) {
            if (!nameToRegistry[_nameOfNGO].activeStatus) {
                nameToRegistry[_nameOfNGO].activeStatus = true;
            }
        }
    }

    function getNGO(string memory _nameOfNGO)
        public
        view
        returns (address, string memory, bytes32, VerificationStatus, bool, uint256)
    {
        return (
            nameToRegistry[_nameOfNGO].addressOfNGO,
            nameToRegistry[_nameOfNGO].nameOfNGO,
            nameToRegistry[_nameOfNGO].documentReference,
            nameToRegistry[_nameOfNGO].verificationStatus,
            nameToRegistry[_nameOfNGO].activeStatus,
            nameToRegistry[_nameOfNGO].blockTime
        );
    }

    function isVerifiedNGO(string memory _nameOfUser) public view returns (bool) {
        return nameToRegistry[_nameOfUser].activeStatus;
    }

    function _stepOneVerificationOfNGO(string memory _nameOfUser) internal view returns (bool) {
        if (nameToRegistry[_nameOfUser].addressOfNGO == address(0)) {
            return false;
        }
        if (nameToRegistry[_nameOfUser].documentReference == bytes32(0)) {
            return false;
        }
        if (nameToRegistry[_nameOfUser].verificationStatus != VerificationStatus.Null) {
            return false;
        }
        if (nameToRegistry[_nameOfUser].activeStatus == true) {
            return false;
        }
        return true;
    }
}

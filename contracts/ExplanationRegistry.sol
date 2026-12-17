// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/// Registry of SHA-256 hashes of AI explanation records.
/// Only the 32-byte hash is stored on-chain; the explanation stays off-chain.
contract ExplanationRegistry {
    struct Record {
        bytes32 hash;
        uint256 timestamp;
        address registrant;
    }

    mapping(uint256 => Record) private records;

    event Registered(uint256 indexed recordId, bytes32 hash, uint256 timestamp);

    /// Register a hash. An existing record ID cannot be overwritten.
    function register(uint256 recordId, bytes32 hash) external {
        require(records[recordId].timestamp == 0, "Already registered");
        records[recordId] = Record(hash, block.timestamp, msg.sender);
        emit Registered(recordId, hash, block.timestamp);
    }

    /// Retrieve the registered hash (used by the Python verifier).
    function getHash(uint256 recordId) external view returns (bytes32) {
        Record storage r = records[recordId];
        require(r.timestamp != 0, "Not found");
        return r.hash;
    }

    /// Retrieve the full stored entry.
    function getRecord(uint256 recordId)
        external view returns (bytes32 hash, uint256 timestamp, address registrant)
    {
        Record storage r = records[recordId];
        require(r.timestamp != 0, "Not found");
        return (r.hash, r.timestamp, r.registrant);
    }

    /// Convenience check for manual testing in Remix.
    function verify(uint256 recordId, bytes32 hash) external view returns (bool) {
        Record storage r = records[recordId];
        return r.timestamp != 0 && r.hash == hash;
    }
}

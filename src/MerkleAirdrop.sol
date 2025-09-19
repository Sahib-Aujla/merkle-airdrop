// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MerkleProof} from "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import {SafeERC20, IERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {EIP712} from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

contract MerkleAirdrop is EIP712 {
    using SafeERC20 for IERC20;

    error MerkleAirdrop__NotInCallerList();
    error MerkleAirdrop__AlreadyClaimed();

    event Claimed(address indexed account, uint256 amount);

    bytes32 private constant MESSAGE_TYPEHASH = keccak256("AirdropClaim(address account,uint256 amount)");

    // define the message hash struct
    struct AirdropClaim {
        address account;
        uint256 amount;
    }

    IERC20 public immutable i_token;
    bytes32 public immutable i_merkleRoot;
    mapping(address claimer => bool hasClaimed) s_claimed;

    constructor(bytes32 merkleRoot, address token) EIP712("MerkleAirdrop", "1") {
        i_merkleRoot = merkleRoot;
        i_token = IERC20(token);
    }

    function claim(address account, uint256 amount, bytes32[] calldata merkleProof, uint8 v, bytes32 r, bytes32 s)
        external
    {
        if (s_claimed[account]) {
            revert MerkleAirdrop__AlreadyClaimed();
        }
        if (!_isValidSignature(account, getMessage(account, amount), v, r, s)) {
            revert MerkleAirdrop__NotInCallerList();
        }
        bytes32 leaf = keccak256(bytes.concat(keccak256(abi.encode(account, amount))));
        if (!MerkleProof.verify(merkleProof, i_merkleRoot, leaf)) {
            revert MerkleAirdrop__NotInCallerList();
        }
        s_claimed[account] = true;
        emit Claimed(account, amount);
        IERC20(i_token).safeTransfer(account, amount);
    }

    function _isValidSignature(address account, bytes32 digest, uint8 v, bytes32 r, bytes32 s)
        internal
        pure
        returns (bool)
    {
        address signer = ECDSA.recover(digest, v, r, s);
        return signer == account;
    }
    /////////////////
    //Getters///////
    /////////////////

    function getMessage(address account, uint256 amount) public view returns (bytes32) {
        return _hashTypedDataV4(keccak256(abi.encode(MESSAGE_TYPEHASH, account, amount)));
    }

    function hasClaimed(address account) external view returns (bool) {
        return s_claimed[account];
    }

    function getAirdropToken() external view returns (address) {
        return address(i_token);
    }

    function getMerkleRoot() external view returns (bytes32) {
        return i_merkleRoot;
    }
}

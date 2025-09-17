// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MerkleProof} from "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import {SafeERC20, IERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract MerkleAirdrop {
    using SafeERC20 for IERC20;

    error MerkleAirdrop__NotInCallerList();

    event Claimed(address indexed account, uint256 amount);

    IERC20 public immutable i_token;
    bytes32 public immutable i_merkleRoot;

    constructor(bytes32 merkleRoot, address token) {
        i_merkleRoot = merkleRoot;
        i_token = IERC20(token);
    }

    function claim(address account, uint256 amount, bytes32[] calldata merkleProof) external {
        bytes32 leaf = keccak256(bytes.concat(keccak256(abi.encode(account, amount))));
        if (!MerkleProof.verify(merkleProof, i_merkleRoot, leaf)) {
            revert MerkleAirdrop__NotInCallerList();
        }

        emit Claimed(account, amount);
        IERC20(i_token).safeTransfer(account, amount);
    }
}

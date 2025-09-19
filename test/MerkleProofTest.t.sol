//SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {MerkleAirdrop} from "../src/MerkleAirdrop.sol";
import {BagelToken} from "../src/BagelToken.sol";
import {ZkSyncChainChecker} from "foundry-devops/src/ZkSyncChainChecker.sol";
import {DeployMerkle} from "../script/DeployMerkle.s.sol";

contract MerkleProofTest is ZkSyncChainChecker, Test {
    // Write your tests here
    MerkleAirdrop merkleAirdrop;
    BagelToken bagelToken;

    address userAdd;
    uint256 userPriv;

    bytes32 merkleRoot = 0xaa5d581231e596618465a56aa0f5870ba6e20785fe436d5bfb82b08662ccc7c4;
    uint256 amountToCollect = (25 * 1e18); // 25.000000
    uint256 amountToSend = amountToCollect * 4;

    bytes32 proofOne = 0x0fd7c981d39bece61f7499702bf59b3114a90e66b51ba2c53abdf7b62986c00a;
    bytes32 proofTwo = 0xe5ebd1e1b5a5478a944ecab36a9a954ac3b6b8216875f6524caa7a1d87096576;
    bytes32[] proof = [proofOne, proofTwo];

    function setUp() external {
        if (!isZkSyncChain()) {
            (merkleAirdrop, bagelToken) = new DeployMerkle().run();
        } else {
            bagelToken = new BagelToken();
            bagelToken.mint(bagelToken.owner(), amountToSend);
            merkleAirdrop = new MerkleAirdrop(merkleRoot, address(bagelToken));
            bagelToken.transfer(address(merkleAirdrop), amountToSend);

           
        }
         (userAdd, userPriv) = makeAddrAndKey("user");
    }

    function testUserCanClaim() external {
        vm.prank(userAdd);
        merkleAirdrop.claim(userAdd, amountToCollect, proof);
        assert(merkleAirdrop.hasClaimed(userAdd) == true);
    }
}

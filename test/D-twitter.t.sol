// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/D-Twitter.sol";

contract DTwitterTest is Test {
    DTwitter dtwitter;

    address alice = address(0x1);
    address bob   = address(0x2);

    function setUp() public {
        dtwitter = new DTwitter();
    }

    function testUserCanCreateProfile() public {
        vm.prank(alice);
        dtwitter.createProfile("alice");

        (string memory username, bool exists) = dtwitter.users(alice);

        assertTrue(exists);
        assertEq(username, "alice");
    }

    function testUserCannotTweetWithoutProfile() public {
        vm.prank(bob);
        vm.expectRevert("Create profile first");
        dtwitter.createTweet("hello");
    }

    function testUserCanTweetAfterProfile() public {
        vm.prank(alice);
        dtwitter.createProfile("alice");

        vm.prank(alice);
        dtwitter.createTweet("hello web3");

        (
            uint256 id,
            address author,
            string memory content,
            uint256 timestamp,
            bool deleted
        ) = dtwitter.tweets(0);

        assertEq(id, 0);
        assertEq(author, alice);
        assertEq(content, "hello web3");
        assertGt(timestamp, 0);
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract DTwitter {

    struct Tweet {
        uint256 id;
        address author;
        string content;
        uint256 timestamp;
        bool deleted;
    }

    struct User {
        string username;
        bool exists;
    }

    Tweet[] public tweets;

    mapping(address => User) public users;
    mapping(string => address) public usernameToAddress;

    mapping(address => mapping(address => bool)) public following;
    mapping(address => uint256) public followersCount;
    mapping(address => uint256) public followingCount;

    function createProfile(string memory _username) public {
        require(!users[msg.sender].exists, "Profile already exists");
        require(usernameToAddress[_username] == address(0), "Username taken");

        users[msg.sender] = User({
            username: _username,
            exists: true
        });

        usernameToAddress[_username] = msg.sender;
    }

    function createTweet(string memory _content) public {
        require(users[msg.sender].exists, "Create profile first");

        tweets.push(
            Tweet({
                id: tweets.length,
                author: msg.sender,
                content: _content,
                timestamp: block.timestamp,
                deleted: false
            })
        );
    }

    function editTweet(uint256 _tweetId, string memory _newContent) public {
        Tweet storage tweet = tweets[_tweetId];

        require(tweet.author == msg.sender, "Not tweet owner");
        require(!tweet.deleted, "Tweet deleted");

        tweet.content = _newContent;
    }

    function deleteTweet(uint256 _tweetId) public {
        Tweet storage tweet = tweets[_tweetId];

        require(tweet.author == msg.sender, "Not tweet owner");
        require(!tweet.deleted, "Already deleted");

        tweet.deleted = true;
    }

    function followUser(address _userToFollow) public {
        require(users[msg.sender].exists, "Create profile first");
        require(users[_userToFollow].exists, "User does not exist");
        require(msg.sender != _userToFollow, "Cannot follow yourself");
        require(!following[msg.sender][_userToFollow], "Already following");

        following[msg.sender][_userToFollow] = true;

        followersCount[_userToFollow] += 1;
        followingCount[msg.sender] += 1;
    }

    function unfollowUser(address _userToUnfollow) public {
        require(following[msg.sender][_userToUnfollow], "Not following");

        following[msg.sender][_userToUnfollow] = false;

        followersCount[_userToUnfollow] -= 1;
        followingCount[msg.sender] -= 1;
    }

    function getFeed() public view returns (Tweet[] memory) {
        uint256 count = 0;

        for (uint256 i = 0; i < tweets.length; i++) {
            if (
                !tweets[i].deleted &&
                (
                    tweets[i].author == msg.sender ||
                    following[msg.sender][tweets[i].author]
                )
            ) {
                count++;
            }
        }

        Tweet[] memory feed = new Tweet[](count);
        uint256 index = 0;

        for (uint256 i = 0; i < tweets.length; i++) {
            if (
                !tweets[i].deleted &&
                (
                    tweets[i].author == msg.sender ||
                    following[msg.sender][tweets[i].author]
                )
            ) {
                feed[index] = tweets[i];
                index++;
            }
        }

        return feed;
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console} from "lib/forge-std/src/Script.sol";
import {HelperConfig, CodeConstants} from "./HelperConfig.s.sol";
import {
    VRFCoordinatorV2_5Mock
} from "lib/chainlink-brownie-contracts/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {LinkToken} from "test/Mock/LinkToken.sol";

contract CreateSubscription is Script {
    function run(
        HelperConfig.NetworkConfig memory config
    ) public returns (uint256) {
        return createSubscriptionUsingConfig(config);
    }

    function createSubscriptionUsingConfig(
        HelperConfig.NetworkConfig memory config
    ) public returns (uint256) {
        address vrfCoordinator = config.vrfCoordinator;
        vm.startBroadcast();
        uint256 subId = VRFCoordinatorV2_5Mock(vrfCoordinator)
            .createSubscription();
        vm.stopBroadcast();
        return subId;
    }
}

contract FundSubscription is Script, CodeConstants {
    uint256 constant LINK_STARTING_BALANCE = 5 ether;
    function run(HelperConfig.NetworkConfig memory config) public {
        fundSubscription(config);
    }

    function fundSubscription(HelperConfig.NetworkConfig memory config) public {
        if (block.chainid == LOCAL_CHAINID) {
            vm.startBroadcast();
            VRFCoordinatorV2_5Mock(config.vrfCoordinator).fundSubscription(
                config.subId,
                LINK_STARTING_BALANCE
            );
            vm.stopBroadcast();
        } else {
            vm.startBroadcast();
            LinkToken(config.linkToken).transferAndCall(
                config.vrfCoordinator,
                LINK_STARTING_BALANCE,
                abi.encode(config.subId)
            );
            vm.stopBroadcast();
        }
    }
}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console} from "lib/forge-std/src/Script.sol";
import {HelperConfig, CodeConstants} from "./HelperConfig.s.sol";
import {
    VRFCoordinatorV2_5Mock
} from "lib/chainlink-brownie-contracts/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {
    IVRFCoordinatorV2Plus
} from "lib/chainlink-brownie-contracts/contracts/src/v0.8/vrf/dev/interfaces/IVRFCoordinatorV2Plus.sol";
import {DevOpsTools} from "lib/foundry-devops/src/DevOpsTools.sol";

contract CreateSubscription is Script, CodeConstants {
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
        uint256 subId;

        if (block.chainid == LOCAL_CHAINID) {
            // Local: use mock
            subId = VRFCoordinatorV2_5Mock(vrfCoordinator).createSubscription();
        } else {
            // Sepolia and other networks: use real coordinator interface
            subId = IVRFCoordinatorV2Plus(vrfCoordinator).createSubscription();
        }

        vm.stopBroadcast();
        return subId;
    }
}

contract FundSubscription is Script, CodeConstants {
    // Local mock only. One fulfilment costs (MOCK_BASE_FEE + gas) / MOCK_WEI_PER_LINK,
    // about 62.5 LINK, so 5 LINK made every fulfilment revert with InsufficientBalance.
    uint256 constant LINK_STARTING_BALANCE = 100 ether;
    function run(HelperConfig.NetworkConfig memory config) public {
        fundSubscription(config);
    }

    function fundSubscription(HelperConfig.NetworkConfig memory config) public {
        console.log("=== Funding Subscription ===");
        console.log("Subscription ID:", config.subId);

        if (block.chainid == LOCAL_CHAINID) {
            vm.startBroadcast();
            VRFCoordinatorV2_5Mock(config.vrfCoordinator).fundSubscription(
                config.subId,
                LINK_STARTING_BALANCE
            );
            vm.stopBroadcast();
            console.log("SUCCESS: Funded subscription on local chain");
        } else {
            // Sepolia: Skip automated funding, user must fund via dashboard
            console.log("=== SEPOLIA FUNDING REQUIRED ===");
            console.log("Subscription ID:", config.subId);
            console.log("Please fund this subscription with LINK via:");
            console.log("https://vrf.chain.link/sepolia");
            console.log("Then add the Raffle contract as a consumer");
        }
    }
}

contract AddConsumer is Script, CodeConstants {
    function run(HelperConfig.NetworkConfig memory config) public {
        addConsumer(config);
    }
    function addConsumer(HelperConfig.NetworkConfig memory config) public {
        addConsumerUsingAddress(config, address(0));
    }
    function addConsumerUsingAddress(
        HelperConfig.NetworkConfig memory config,
        address raffleAddress
    ) public {
        if (raffleAddress == address(0)) {
            raffleAddress = DevOpsTools.get_most_recent_deployment(
                "Raffle",
                block.chainid
            );
        }

        console.log("=== Adding Consumer ===");
        console.log("Consumer address:", raffleAddress);
        console.log("Subscription ID:", config.subId);

        if (block.chainid == LOCAL_CHAINID) {
            vm.startBroadcast();
            VRFCoordinatorV2_5Mock(config.vrfCoordinator).addConsumer(
                config.subId,
                raffleAddress
            );
            vm.stopBroadcast();
            console.log("SUCCESS: Added consumer on local chain!");
        } else {
            // Sepolia: Must be done via VRF dashboard after funding
            console.log("=== SEPOLIA: CONSUMER SETUP REQUIRED ===");
            console.log("Visit: https://vrf.chain.link/sepolia");
            console.log("1. Select subscription:", config.subId);
            console.log("2. Click 'Add Consumer'");
            console.log("3. Paste this address:", raffleAddress);
            console.log("4. Confirm the transaction");
        }
    }
}

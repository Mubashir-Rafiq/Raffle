// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script} from "lib/forge-std/src/Script.sol";
import {HelperConfig} from "./HelperConfig.s.sol";
import {Raffle} from "../src/Raffle.sol";
import {
    CreateSubscription,
    FundSubscription,
    AddConsumer
} from "./Interactions.s.sol";
import {
    VRFCoordinatorV2_5Mock
} from "lib/chainlink-brownie-contracts/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
contract DeployRaffle is Script {
    function run() public returns (Raffle, HelperConfig) {
        return deployContract();
    }

    function deployContract() public returns (Raffle, HelperConfig) {
        HelperConfig helperConfig = new HelperConfig();
        HelperConfig.NetworkConfig memory config = helperConfig
            .getNetworkConfigByChainId(block.chainid);

        if (config.subId == 0) {
            CreateSubscription createSubscription = new CreateSubscription();
            config.subId = createSubscription.run(config);

            FundSubscription fundSubscription = new FundSubscription();
            fundSubscription.run(config);
        }

        vm.startBroadcast();
        Raffle raffle = new Raffle(
            config.entryFees,
            config.durationOfRaffle,
            config.vrfCoordinator,
            config.keyHash,
            config.subId,
            config.callbackGasLimit
        );
        vm.stopBroadcast();

        // For local testing, add consumer directly
        if (block.chainid == 31337) {
            vm.startBroadcast();
            VRFCoordinatorV2_5Mock(config.vrfCoordinator).addConsumer(
                config.subId,
                address(raffle)
            );
            vm.stopBroadcast();
        } else {
            AddConsumer addConsumer = new AddConsumer();
            addConsumer.run(config);
        }

        return (raffle, helperConfig);
    }
}

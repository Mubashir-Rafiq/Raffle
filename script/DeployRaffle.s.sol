// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script} from "lib/forge-std/src/Script.sol";
import {HelperConfig} from "./HelperConfig.s.sol";
import {Raffle} from "../src/Raffle.sol";
import {CreateSubscription, FundSubscription} from "./Interactions.s.sol";
contract DeployRaffle is Script {
    function run() public returns(Raffle, HelperConfig) {
        return deployContract();
    }

    function deployContract() public returns (Raffle, HelperConfig) {
        HelperConfig helperConfig = new HelperConfig();
        HelperConfig.NetworkConfig memory config = helperConfig.getNetworkConfigByChainId(block.chainid);

        if (config.subId == 0){
            CreateSubscription createSubscription = new CreateSubscription();
            config.subId = createSubscription.run(config);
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

        return (raffle, helperConfig);
    }
}

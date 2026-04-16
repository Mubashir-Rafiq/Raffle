// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script} from "lib/forge-std/src/Script.sol";
import {
    VRFCoordinatorV2_5Mock
} from "lib/chainlink-brownie-contracts/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {LinkToken} from "test/Mock/LinkToken.sol";

error HelperConfig__InvalidChainId();

abstract contract CodeConstants {
    uint256 constant ETH_SEPOLIA_CHAINID = 11155111;
    uint256 constant LOCAL_CHAINID = 31337;
    uint96 constant MOCK_BASE_FEE = 0.25 ether;
    uint96 constant MOCK_GASPRICE = 1e9;
    int256 constant MOCK_WEI_PER_LINK = 4e15;
}

contract HelperConfig is CodeConstants, Script {
    struct NetworkConfig {
        uint256 entryFees;
        uint256 durationOfRaffle;
        address vrfCoordinator;
        bytes32 keyHash;
        uint256 subId;
        uint32 callbackGasLimit;
        address linkToken;
    }

    NetworkConfig public activeNetworkConfig;

    function getNetworkConfigByChainId(
        uint256 chainId
    ) public returns (NetworkConfig memory) {
        if (chainId == ETH_SEPOLIA_CHAINID) {
            activeNetworkConfig = getSepoliaEthConfig();
        } else if (chainId == LOCAL_CHAINID) {
            activeNetworkConfig = getOrCreateAnvilConfig();
        } else {
            revert HelperConfig__InvalidChainId();
        }
        return activeNetworkConfig;
    }

    function getSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        return
            NetworkConfig({
                entryFees: 1 ether,
                durationOfRaffle: 30,
                vrfCoordinator: address(
                    0x9DdfaCa8183c41ad55329BdeeD9F6A8d53168B1B
                ),
                keyHash: 0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae,
                subId: 0,
                callbackGasLimit: 500000,
                linkToken: 0x779877A7B0D9E8603169DdbD7836e478b4624789
            });
    }

    function getOrCreateAnvilConfig() public returns (NetworkConfig memory) {
        if (activeNetworkConfig.vrfCoordinator != address(0)) {
            return activeNetworkConfig;
        }

        vm.startBroadcast();
        VRFCoordinatorV2_5Mock vrfCoordinatorMock = new VRFCoordinatorV2_5Mock(
            MOCK_BASE_FEE,
            MOCK_GASPRICE,
            MOCK_WEI_PER_LINK
        );
        LinkToken linkToken = new LinkToken();
        vm.stopBroadcast();

        return
            NetworkConfig({
                entryFees: 1 ether,
                durationOfRaffle: 30,
                vrfCoordinator: address(vrfCoordinatorMock),
                keyHash: 0x0,
                subId: 0,
                callbackGasLimit: 500000,
                linkToken: address(linkToken)
            });
    }
}

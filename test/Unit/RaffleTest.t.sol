// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {DeployRaffle} from "script/DeployRaffle.s.sol";
import {HelperConfig} from "script/HelperConfig.s.sol";
import {Raffle} from "src/Raffle.sol";
import {Test} from "lib/forge-std/src/Test.sol";
import {console} from "forge-std/console.sol";
import {
    VRFCoordinatorV2_5Mock
} from "lib/chainlink-brownie-contracts/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";

contract RaffleTest is Test {
    Raffle public raffle;
    HelperConfig public helperConfig;

    address public PLAYER = makeAddr("PLAYER");
    uint256 public constant PLAYER_STARTING_BALANCE = 10 ether;

    event WinnerPicked(address indexed winner);
    event participantEntered(address indexed sender);

    function setUp() external {
        DeployRaffle deployer = new DeployRaffle();
        (raffle, helperConfig) = deployer.run();
        vm.deal(PLAYER, PLAYER_STARTING_BALANCE);
    }

    function testRaffleStartsWithOpenState() external {
        assert(raffle.getRaffleState() == Raffle.RaffleState.OPEN);
    }

    function testRaffleRevertsWithNotEnoughFees() external {
        //Arrange
        vm.prank(PLAYER);
        vm.expectRevert(Raffle.Raffle__NotEnoughFees.selector);
        //Act /Assert
        raffle.enterRaffle();
    }
    function testIfPlayerAdded() external {
        //Arrange
        vm.startPrank(PLAYER);
        //Act
        raffle.enterRaffle{value: raffle.getEntryFee()}();
        vm.stopPrank();
        //console.log(raffle.getEntryFee());
        //console.log(Raffle.i_entryFees);
        //Assert
        assert(raffle.getParticipant(0) == PLAYER);
    }

    function testEventParticipantAddedEmit() external {
        //Arrange
        vm.expectEmit(true, false, false, false, address(raffle));
        emit participantEntered(PLAYER);
        vm.startPrank(PLAYER);
        //Act
        raffle.enterRaffle{value: raffle.getEntryFee()}();
        vm.stopPrank();
        //Assert
    }

    function testEventWinnerPickedEmit() external {
        //Arrange
        vm.startPrank(PLAYER);
        raffle.enterRaffle{value: raffle.getEntryFee()}();
        vm.stopPrank();
        console.log("Participant:", raffle.getParticipant(0));

        vm.warp(block.timestamp + 31);
        vm.roll(block.number + 1);

        // Get VRF Coordinator mock and call performUpkeep
        HelperConfig.NetworkConfig memory config = helperConfig
            .getNetworkConfigByChainId(block.chainid);
        VRFCoordinatorV2_5Mock vrfCoordinator = VRFCoordinatorV2_5Mock(
            config.vrfCoordinator
        );
        raffle.performUpkeep("");

        //Act - Expect WinnerPicked event when fulfilling random words
        vm.expectEmit(true, false, false, false, address(raffle));
        emit WinnerPicked(PLAYER);
        vrfCoordinator.fulfillRandomWords(1, address(raffle));

        //Assert
    }
}

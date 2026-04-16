// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {DeployRaffle} from "script/DeployRaffle.s.sol";
import {HelperConfig} from "script/HelperConfig.s.sol";
import {Raffle} from "src/Raffle.sol";
import {Test} from "lib/forge-std/src/Test.sol";
import {console2} from "forge-std/console2.sol";
import {
    VRFCoordinatorV2_5Mock
} from "lib/chainlink-brownie-contracts/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {Vm} from "forge-std/Vm.sol";

contract RaffleTest is Test {
    Raffle public raffle;
    HelperConfig public helperConfig;
    HelperConfig.NetworkConfig config;

    address public PLAYER = makeAddr("PLAYER");
    uint256 public constant PLAYER_STARTING_BALANCE = 25 ether;

    event WinnerPicked(address indexed winner);
    event participantEntered(address indexed sender);

    function setUp() external {
        DeployRaffle deployer = new DeployRaffle();
        (raffle, helperConfig) = deployer.run();
        config = helperConfig.getNetworkConfigByChainId(block.chainid);

        vm.deal(PLAYER, PLAYER_STARTING_BALANCE);
    }

    modifier raffleEntered() {
        vm.startPrank(PLAYER);
        raffle.enterRaffle{value: raffle.getEntryFee()}();
        vm.stopPrank();
        vm.warp(block.timestamp + 31);
        vm.roll(block.number + 1);
        _;
    }

    modifier skipInCaseOfFork() {
        if (block.chainid == 11155111) {
            return;
        }
        _;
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

    function testEventWinnerPickedEmit() external skipInCaseOfFork {
        //Arrange
        vm.startPrank(PLAYER);
        raffle.enterRaffle{value: raffle.getEntryFee()}();
        vm.stopPrank();
        // console.log("Participant:", raffle.getParticipant(0));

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

    function testPerformUpkeepUpdatesRaffleStateAndEmitEvent()
        public
        raffleEntered
    {
        //Act
        vm.recordLogs();
        raffle.performUpkeep("");
        Vm.Log[] memory entries = vm.getRecordedLogs();

        // console.log(
        //     "Address of the Emitter of first log :",
        //     entries[0].emitter
        // );
        // console.log(
        //     "Address of the Emitter of second log :",
        //     entries[1].emitter
        // );
        // console.log("Address of the Raffle Contract :", address(raffle));
        //Assert
        assert(entries[1].topics[1] > 0);
        assert(Raffle.RaffleState.CALCULATING == raffle.getRaffleState());
    }

    function testFulfillRandomWordsFunctionality()
        public
        raffleEntered
        skipInCaseOfFork
    {
        //Arrange
        for (uint160 i = 1; i <= 4; i++) {
            address payable participant = payable(address(i));
            vm.deal(participant, 25 ether);
            vm.startPrank(participant);
            raffle.enterRaffle{value: raffle.getEntryFee()}();
            vm.stopPrank();
        }
        vm.recordLogs();
        raffle.performUpkeep("");
        Vm.Log[] memory entries = vm.getRecordedLogs();
        uint256 requestId = uint256(entries[1].topics[1]);

        // console2.log("Number of log entries:", entries.length);
        // console2.log("Request Id Info:", requestId);
        // console2.log(
        //     "Address of the Emitter of second log :",
        //     entries[1].emitter
        // );
        // console2.log(
        //     "balance of the Raffle Contract :",
        //     address(raffle).balance
        // );
        //Act
        VRFCoordinatorV2_5Mock(config.vrfCoordinator).fulfillRandomWords(
            requestId,
            address(raffle)
        );

        assert(block.timestamp >= raffle.getStartTime());
        assert(Raffle.RaffleState.OPEN == raffle.getRaffleState());
        uint256 winnerBalance = raffle.getRecentWinner().balance;
        uint256 expectedWinnerBalance = PLAYER_STARTING_BALANCE +
            (4 * raffle.getEntryFee());
        // console2.log("winnerBalance :", winnerBalance);
        // console2.log("expectedWinnerBalance :", expectedWinnerBalance);

        // console2.log("Address of indx 1 :", raffle.getParticipant(1));
        // console2.log("Winner address :", raffle.getRecentWinner());
        // console2.log("Test Contract address :", address(this));

        assert(winnerBalance == expectedWinnerBalance);
    }
}

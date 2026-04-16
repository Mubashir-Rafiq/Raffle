-include .env

.PHONY : all test deploy deploy-sepolia

build :; forge build
test :; forge test
install :
	forge install cyfrin/foundry-devops@0.2.2 && forge install smartcontractkit/chainlink-brownie-contracts@1.1.1 && forge install foundry-rs/forge-std@v1.8.2 && forge install transmissions11/solmate@v6

# Deploy to local Anvil (automatic subscription creation and funding)
deploy :
	@forge script script/DeployRaffle.s.sol:DeployRaffle --rpc-url http://localhost:8545 --broadcast

# Deploy to Sepolia testnet (automatic subscription creation, requires manual funding and consumer)
deploy-sepolia :
	@forge script script/DeployRaffle.s.sol:DeployRaffle --rpc-url $(SEPOLIA_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast
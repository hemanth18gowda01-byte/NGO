## Foundry

**Foundry is a blazing fast, portable and modular toolkit for Ethereum application development written in Rust.**

Foundry consists of:

- **Forge**: Ethereum testing framework (like Truffle, Hardhat and DappTools).
- **Cast**: Swiss army knife for interacting with EVM smart contracts, sending transactions and getting chain data.
- **Anvil**: Local Ethereum node, akin to Ganache, Hardhat Network.
- **Chisel**: Fast, utilitarian, and verbose solidity REPL.

## Documentation

https://book.getfoundry.sh/

## Usage

### Build

```shell
$ forge build
```

### Test

```shell
$ forge test
```

### Format

```shell
$ forge fmt
```

### Gas Snapshots

```shell
$ forge snapshot
```

### Anvil

```shell
$ anvil
```

### Deploy

```shell
$ forge script script/Counter.s.sol:CounterScript --rpc-url <your_rpc_url> --private-key <your_private_key>
```

### Cast

```shell
$ cast <subcommand>
```

### Help

```shell
$ forge --help
$ anvil --help
$ cast --help
```
# Deployment Info
[⠊] Compiling...
No files changed, compilation skipped
Script ran successfully.

== Logs ==
  NGORegistry: 0x84fF2d2Cfa3FFF5c5C66ad9DA67C60696e616D23
  CampaignManager: 0xc2CE729A445ffbCC7D31AD55DCd8b4c516AE73D3
  DonationVault: 0x7F6055f0222aA75954Ac5aA2BB31E318bB3520D0
  FundAllocation: 0x1A3FD50204D850E444C50Ff8d4C0A249Ea6D9547
  ResourceRegistry: 0xebA874Fb7f91B53BD278dcF588B630fFCeb8D6C2
  VolunteerRegistry: 0x3640730567a294EBBDd555bC8a69FF2EE4976a1C

## Setting up 1 EVM.

==========================

Chain 11155111

Estimated max fee per gas: 0.267663108 gwei
Estimated base fee per gas: 0.123831554 gwei
Estimated max priority fee per gas: 0.02 gwei

Estimated total gas used for script: 72303959

Estimated amount required: 0.019353102386644572 ETH

==========================
Archived `/Users/hemanthgowdaa/Library/CloudStorage/OneDrive-MSRamaiahUniversityofAppliedSciences/NGO/cache/DeployAll.s.sol/11155111/run-latest.json.recovery.json` to `/Users/hemanthgowdaa/Library/CloudStorage/OneDrive-MSRamaiahUniversityofAppliedSciences/NGO/cache/DeployAll.s.sol/11155111/run-latest.json.recovery.1798093868252.json`
Archived `/Users/hemanthgowdaa/Library/CloudStorage/OneDrive-MSRamaiahUniversityofAppliedSciences/NGO/broadcast/DeployAll.s.sol/11155111/run-latest.json` to `/Users/hemanthgowdaa/Library/CloudStorage/OneDrive-MSRamaiahUniversityofAppliedSciences/NGO/broadcast/DeployAll.s.sol/11155111/run-latest.1798093868252.json`
Archived `/Users/hemanthgowdaa/Library/CloudStorage/OneDrive-MSRamaiahUniversityofAppliedSciences/NGO/cache/DeployAll.s.sol/11155111/run-latest.json` to `/Users/hemanthgowdaa/Library/CloudStorage/OneDrive-MSRamaiahUniversityofAppliedSciences/NGO/cache/DeployAll.s.sol/11155111/run-latest.1798093868252.json`
                                                                                                                      ##### sepolia                                                                                                         ✅  [Success] Hash: 0x9b5b62da2f2af554f9ee10732279d35ff1ea030db9e9ee58ebf0ab81e5fdd6dc                                Contract: NGORegistry                                                                                                 Contract Address: 0x84fF2d2Cfa3FFF5c5C66ad9DA67C60696e616D23                                                          Block: 12401281                                                                                                       Paid: 0.001455378175704504 ETH (10361049 gas * 0.140466296 gwei)                                                                                                                                                                            
                                                                                                                      ##### sepolia                                                                                                         ✅  [Success] Hash: 0x24ae5dc47d1e6fc23b92ea6084a9ad7f2143d0e19353213651d115ed3072eea3                                Contract: CampaignManager                                                                                             Contract Address: 0xc2CE729A445ffbCC7D31AD55DCd8b4c516AE73D3                                                          Block: 12401282                                                                                                       Paid: 0.001615228895503421 ETH (10709369 gas * 0.150823909 gwei)                                                                                                                                                                            
                                                                                                                      ##### sepolia                                                                                                         ✅  [Success] Hash: 0x7562e309c7d7643cf9acfdd31ad4acb2d5ec5c1ee87d3d186b02ea4b08d6afe4                                Contract: DonationVault                                                                                               Contract Address: 0x7F6055f0222aA75954Ac5aA2BB31E318bB3520D0                                                          Block: 12401283                                                                                                       Paid: 0.001135484908313497 ETH (7767541 gas * 0.146183317 gwei)                                                                                                                                                                             
                                                                                                                      ##### sepolia                                                                                                         ✅  [Success] Hash: 0xff2c3122ad5463f4eda245e476a01b69051b42dfb87fe268d232bc59efce2e4e                                Contract: CampaignManager                                                                                             Function: setDonationVault(address)                                                                                   Block: 12401284                                                                                                       Paid: 0.00001968056333415 ETH (134349 gas * 0.14648835 gwei)                                                                                                                                                                                
                                                                                                                      ##### sepolia                                                                                                         ✅  [Success] Hash: 0xb38809b0861b109b464a1be0011913af02821a172e895cd2697fb9770369a961                                Contract: FundAllocation                                                                                              Contract Address: 0x1A3FD50204D850E444C50Ff8d4C0A249Ea6D9547                                                          Block: 12401285                                                                                                       Paid: 0.000905292937411992 ETH (6326046 gas * 0.143105652 gwei)                                                                                                                                                                             
                                                                                                                      ##### sepolia                                                                                                         ✅  [Success] Hash: 0xdb211b588806236f21ea52e674b1f8aa41815f7d464944869a3f0f54215818ef                                Contract: ResourceRegistry                                                                                            Contract Address: 0xebA874Fb7f91B53BD278dcF588B630fFCeb8D6C2                                                          Block: 12401286                                                                                                       Paid: 0.001036520556409 ETH (7490474 gas * 0.1383785 gwei)                                                                                                                                                                                  
                                                                                                                      ##### sepolia                                                                                                         ✅  [Success] Hash: 0x1ee075a6a078944f30b15b99b5f019ddb9f23b5d75da3425114c9ef9ab51d887                                Contract: VolunteerRegistry                                                                                           Contract Address: 0x3640730567a294EBBDd555bC8a69FF2EE4976a1C                                                          Block: 12401287                                                                                                       Paid: 0.00187066426760301 ETH (12821209 gas * 0.14590389 gwei)                                                                                                                                                                              
✅ Sequence #1 on sepolia | Total Paid: 0.008038250304279574 ETH (55610037 gas * avg 0.144478559 gwei)                                                                                                                                      

==========================

ONCHAIN EXECUTION COMPLETE & SUCCESSFUL.

Deployed contracts (chain 11155111):
  NGORegistry        0x84fF2d2Cfa3FFF5c5C66ad9DA67C60696e616D23
  CampaignManager    0xc2CE729A445ffbCC7D31AD55DCd8b4c516AE73D3
  DonationVault      0x7F6055f0222aA75954Ac5aA2BB31E318bB3520D0
  FundAllocation     0x1A3FD50204D850E444C50Ff8d4C0A249Ea6D9547
  ResourceRegistry   0xebA874Fb7f91B53BD278dcF588B630fFCeb8D6C2
  VolunteerRegistry  0x3640730567a294EBBDd555bC8a69FF2EE4976a1C

Transactions saved to: /Users/hemanthgowdaa/Library/CloudStorage/OneDrive-MSRamaiahUniversityofAppliedSciences/NGO/broadcast/DeployAll.s.sol/11155111/run-latest.json

Sensitive values saved to: /Users/hemanthgowdaa/Library/CloudStorage/OneDrive-MSRamaiahUniversityofAppliedSciences/NGO/cache/DeployAll.s.sol/11155111/run-latest.json


# AquaFlow

A water crisis synthetic protocol that tokenizes desalination technology, aquifer management, and freshwater resource scarcity as tradeable on-chain assets on the Stacks blockchain.

## Overview

AquaFlow addresses the global water crisis by creating a decentralized marketplace for water-related assets. The protocol enables the tokenization of physical water infrastructure and resources, making them tradeable and measurable on the blockchain. This creates transparency, liquidity, and efficient resource allocation for critical water assets worldwide.

## Features

- **Asset Tokenization**: Convert water assets (desalination plants, aquifers, freshwater resources) into fungible tokens
- **SIP-010 Compliance**: Fully compliant with the Stacks fungible token standard
- **Multi-Asset Support**: Three distinct asset types - desalination facilities, aquifer management systems, and freshwater resources
- **Role-Based Access Control**: Authorize operators for asset management with specific roles
- **Trading Marketplace**: Built-in trading functionality for asset-backed tokens
- **Comprehensive Tracking**: Full audit trail of all trades and asset modifications
- **Asset Lifecycle Management**: Register, tokenize, update, and deactivate assets
- **Transparent Valuation**: On-chain asset valuation and capacity tracking

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Token Standard**: SIP-010 Fungible Token
- **Token Symbol**: AQUA
- **Token Name**: AquaFlow Token
- **Decimals**: 6
- **Epoch**: Latest

### Asset Types

1. **Desalination** (Type 1): Tokenized desalination plants and technology
2. **Aquifer** (Type 2): Aquifer management systems and underground water reserves
3. **Freshwater** (Type 3): Freshwater resource pools and scarcity metrics

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (v2.0.0 or higher)
- [Node.js](https://nodejs.org/) (v18 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AquaFlow
```

2. Navigate to the contract directory:
```bash
cd AquaFlow_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
npm test
```

## Usage Examples

### Initialize the Contract

The contract must be initialized before any operations can be performed. Only the contract owner can initialize:

```clarity
(contract-call? .AquaFlow initialize)
```

### Register a Water Asset

Register a new desalination plant with 1,000,000 cubic meter capacity:

```clarity
(contract-call? .AquaFlow register-water-asset
  u1                                  ;; asset-type: desalination
  "Dubai, UAE"                        ;; location
  u1000000                            ;; capacity in cubic meters
  u5000000                            ;; initial value in micro-STX
)
```

Register an aquifer management system:

```clarity
(contract-call? .AquaFlow register-water-asset
  u2                                  ;; asset-type: aquifer
  "Ogallala, USA"                     ;; location
  u500000000                          ;; capacity in cubic meters
  u10000000                           ;; initial value in micro-STX
)
```

### Tokenize an Asset

Convert a water asset into fungible tokens (must be asset owner):

```clarity
(contract-call? .AquaFlow tokenize-asset
  u1                                  ;; asset-id
  u1000000                            ;; token amount (1 AQUA with 6 decimals)
)
```

### Transfer Asset Tokens

Transfer tokens from one holder to another:

```clarity
(contract-call? .AquaFlow transfer-asset-tokens
  u1                                  ;; asset-id
  u500000                             ;; amount (0.5 AQUA)
  tx-sender                           ;; sender (must be tx-sender)
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM ;; recipient
)
```

### Trade Asset Tokens

Execute a trade with a specified buyer:

```clarity
(contract-call? .AquaFlow trade-asset-tokens
  u1                                  ;; asset-id
  u100000                             ;; amount (0.1 AQUA)
  u50                                 ;; price per token
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM ;; buyer
)
```

### Query Asset Information

Get complete details about a water asset:

```clarity
(contract-call? .AquaFlow get-asset-details u1)
```

Get token balance for a specific asset:

```clarity
(contract-call? .AquaFlow get-asset-token-balance
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  u1
)
```

Get overall contract statistics:

```clarity
(contract-call? .AquaFlow get-contract-stats)
```

### Authorize Operators

Grant an operator permission to manage assets:

```clarity
(contract-call? .AquaFlow authorize-operator
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  "Resource Manager"
)
```

## Contract Functions Documentation

### Public Functions

#### `initialize`
Initializes the contract. Can only be called once by the contract owner.

**Returns:** `(response bool uint)`

#### `register-water-asset`
Registers a new water asset on the platform.

**Parameters:**
- `asset-type` (uint): Type of asset (1=desalination, 2=aquifer, 3=freshwater)
- `location` (string-ascii 100): Geographic location of the asset
- `capacity` (uint): Total capacity in cubic meters
- `initial-value` (uint): Initial valuation in micro-STX

**Returns:** `(response uint uint)` - The new asset ID on success

**Permissions:** Contract owner or authorized operator

#### `tokenize-asset`
Issues fungible tokens backed by a water asset.

**Parameters:**
- `asset-id` (uint): ID of the asset to tokenize
- `token-amount` (uint): Number of tokens to mint

**Returns:** `(response bool uint)`

**Permissions:** Asset owner only

#### `transfer-asset-tokens`
Transfers asset-backed tokens between users.

**Parameters:**
- `asset-id` (uint): ID of the asset
- `amount` (uint): Number of tokens to transfer
- `sender` (principal): Sender address (must be tx-sender)
- `recipient` (principal): Recipient address

**Returns:** `(response bool uint)`

#### `trade-asset-tokens`
Executes a trade of asset tokens at a specified price.

**Parameters:**
- `asset-id` (uint): ID of the asset being traded
- `amount` (uint): Number of tokens to trade
- `price` (uint): Price per token
- `buyer` (principal): Buyer's address

**Returns:** `(response uint uint)` - Trade ID on success

#### `update-asset-value`
Updates the current market value of a water asset.

**Parameters:**
- `asset-id` (uint): ID of the asset
- `new-value` (uint): New valuation in micro-STX

**Returns:** `(response bool uint)`

**Permissions:** Asset owner or authorized operator

#### `deactivate-asset`
Marks an asset as inactive.

**Parameters:**
- `asset-id` (uint): ID of the asset to deactivate

**Returns:** `(response bool uint)`

**Permissions:** Asset owner only

#### `authorize-operator`
Grants operator privileges to an address.

**Parameters:**
- `operator` (principal): Address to authorize
- `role` (string-ascii 50): Role description

**Returns:** `(response bool uint)`

**Permissions:** Contract owner only

#### `revoke-operator`
Removes operator privileges from an address.

**Parameters:**
- `operator` (principal): Address to revoke

**Returns:** `(response bool uint)`

**Permissions:** Contract owner only

### Read-Only Functions

#### `get-asset-details`
Returns complete information about a water asset.

**Parameters:**
- `asset-id` (uint): ID of the asset

**Returns:** Asset details or none

#### `get-asset-token-balance`
Returns the token balance for a specific asset and holder.

**Parameters:**
- `holder` (principal): Address of the token holder
- `asset-id` (uint): ID of the asset

**Returns:** `uint` - Balance amount

#### `get-asset-total-tokens`
Returns the total number of tokens issued for an asset.

**Parameters:**
- `asset-id` (uint): ID of the asset

**Returns:** `uint` - Total tokens

#### `is-operator`
Checks if an address has operator privileges.

**Parameters:**
- `address` (principal): Address to check

**Returns:** `bool`

#### `get-operator-role`
Returns operator information for an address.

**Parameters:**
- `operator` (principal): Operator address

**Returns:** Operator details or none

#### `get-trade-details`
Returns information about a specific trade.

**Parameters:**
- `trade-id` (uint): ID of the trade

**Returns:** Trade details or none

#### `get-contract-stats`
Returns overall contract statistics including total assets and token supply.

**Returns:** Statistics object

#### `get-balance`
Returns the AQUA token balance for an account (SIP-010 standard).

**Parameters:**
- `account` (principal): Account address

**Returns:** `(response uint uint)`

#### `get-name`
Returns the token name.

**Returns:** `(response string-ascii uint)` - "AquaFlow Token"

#### `get-symbol`
Returns the token symbol.

**Returns:** `(response string-ascii uint)` - "AQUA"

#### `get-decimals`
Returns the number of decimals.

**Returns:** `(response uint uint)` - 6

#### `get-total-supply`
Returns the total token supply.

**Returns:** `(response uint uint)`

#### `get-token-uri`
Returns the token metadata URI.

**Returns:** `(response (optional string-ascii) uint)`

## Deployment Guide

### Local Development (Clarinet Console)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy and initialize:
```clarity
(contract-call? .AquaFlow initialize)
```

### Testnet Deployment

1. Configure your Clarinet.toml for testnet deployment

2. Generate a deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

4. Initialize the contract after deployment using the Stacks CLI or web wallet

### Mainnet Deployment

1. Thoroughly test on testnet and conduct security audits

2. Generate mainnet deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review and verify the deployment plan

4. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

5. Initialize the contract and verify all functions work as expected

## Security Notes

### Important Considerations

1. **Single Initialization**: The contract can only be initialized once. Ensure the deploying address is secure.

2. **Asset Ownership**: Only asset owners can tokenize their assets and deactivate them. Verify ownership before transferring assets.

3. **Operator Privileges**: Authorized operators can register assets and update valuations. Grant operator status only to trusted entities.

4. **Token Transfers**: The `transfer-asset-tokens` function requires the sender to be tx-sender. This prevents unauthorized transfers.

5. **Price Validation**: All price and value inputs must be greater than zero to prevent zero-value exploits.

6. **Asset Validation**: Asset types are restricted to predefined constants (1, 2, or 3) to ensure data integrity.

7. **Balance Checks**: Token transfers validate sufficient balance before execution to prevent overdrafts.

### Best Practices

- **Access Control**: Regularly audit authorized operators and revoke access when no longer needed
- **Asset Verification**: Verify real-world asset ownership before registration on-chain
- **Value Updates**: Implement off-chain oracle systems for accurate asset valuation
- **Trade Monitoring**: Monitor trade history for unusual patterns or potential manipulation
- **Testing**: Always test contract interactions on testnet before mainnet deployment
- **Key Management**: Use hardware wallets or multi-sig solutions for contract owner keys
- **Audits**: Conduct thorough security audits before handling significant asset values

### Known Limitations

1. **No Built-in STX Payments**: The trade function records trades but doesn't handle STX payments automatically. Implement payment logic separately.

2. **Simplified Trading**: The marketplace function is basic. Consider integrating with dedicated DEX protocols for advanced trading features.

3. **No Fractional Deactivation**: Assets can only be fully deactivated, not partially. Plan token issuance accordingly.

4. **Location Data**: Location is stored as string-ascii with 100 character limit. Consider structured location data for advanced queries.

## Testing

Run the test suite:

```bash
cd AquaFlow_contract
npm test
```

Run tests with coverage and cost analysis:

```bash
npm run test:report
```

Watch mode for continuous testing during development:

```bash
npm run test:watch
```

## License

ISC

## Contributing

Contributions are welcome. Please ensure all tests pass and follow Clarity best practices when submitting pull requests.

## Contact

For questions, issues, or collaboration opportunities, please open an issue on the project repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Part of the effort to address global water scarcity through blockchain technology and transparent resource management.

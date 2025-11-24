# DragonGold (DGOLD) 🐉

A fantasy-themed SIP-010 compliant fungible token for legendary blockchain adventures on the Stacks blockchain.

## Overview

DragonGold is a fully compliant SIP-010 fungible token implementation with a rich fantasy theme. The token represents legendary treasure stored in vaults, guarded by dragons, and managed by keepers and guardians.

## Token Specifications

- **Name:** DragonGold
- **Symbol:** DGOLD
- **Decimals:** 6
- **Total Supply:** 7,777,777,777 DGOLD (7,777,777,777.000000 with decimals)
- **Standard:** SIP-010 Fungible Token
- **Metadata URI:** https://dragongold.realm/legendary-metadata.json

## Features

### Core SIP-010 Functions

- ✅ Full SIP-010 trait compliance
- ✅ Transfer tokens between principals
- ✅ Query balances, total supply, and token metadata
- ✅ Standard token information getters

### Extended Functionality

- **Minting:** Dragon Lord can forge new treasure
- **Burning:** Token holders can melt their treasure
- **Allowances:** Guardian permission system for delegated transfers
- **Transfer-from:** Guardians can transfer on behalf of keepers

## Contract Architecture

### Constants

- `dragon-lord`: The contract deployer (tx-sender at deployment)
- `total-treasure`: Initial supply of 7,777,777,777,000000 (with 6 decimals)

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u400 | `err-lord-only` | Action restricted to dragon lord only |
| u401 | `err-not-treasure-keeper` | Sender is not the token owner |
| u402 | `err-insufficient-treasure` | Insufficient balance for operation |
| u403 | `err-invalid-hoard` | Invalid amount (e.g., zero or negative) |

### Data Structures

**Maps:**
- `treasure-vaults`: Maps principals to their token balances
- `guardian-permissions`: Maps {keeper, guardian} pairs to allowance amounts

**Variables:**
- `dragon-hoard`: Tracks the total supply (mutable for mint/burn)

## Functions

### SIP-010 Standard Functions

#### `transfer`
```clarity
(transfer (gold-amount uint) (keeper principal) (recipient principal) (scroll (optional (buff 34))))
```
Transfers tokens from keeper to recipient. Only the keeper (token owner) can initiate.

#### `get-name`
```clarity
(get-name)
```
Returns the token name: "DragonGold"

#### `get-symbol`
```clarity
(get-symbol)
```
Returns the token symbol: "DGOLD"

#### `get-decimals`
```clarity
(get-decimals)
```
Returns the number of decimals: 6

#### `get-balance`
```clarity
(get-balance (keeper principal))
```
Returns the token balance for a given principal.

#### `get-total-supply`
```clarity
(get-total-supply)
```
Returns the current total supply of tokens.

#### `get-token-uri`
```clarity
(get-token-uri)
```
Returns the metadata URI for the token.

### Extended Functions

#### `mint`
```clarity
(mint (gold-amount uint) (recipient principal))
```
**Restricted to Dragon Lord only.** Creates new tokens and adds them to the recipient's vault. Increases total supply.

#### `burn`
```clarity
(burn (gold-amount uint))
```
Destroys tokens from the sender's vault. Decreases total supply.

#### `approve`
```clarity
(approve (guardian principal) (gold-amount uint))
```
Grants a guardian permission to transfer up to `gold-amount` tokens on behalf of the caller.

#### `transfer-from`
```clarity
(transfer-from (gold-amount uint) (keeper principal) (recipient principal))
```
Allows a guardian to transfer tokens from a keeper's vault to a recipient, using previously approved allowance.

#### `get-allowance`
```clarity
(get-allowance (keeper principal) (guardian principal))
```
Returns the amount of tokens a guardian is allowed to transfer on behalf of a keeper.

#### `get-contract-owner`
```clarity
(get-contract-owner)
```
Returns the dragon lord (contract owner) address.

## Events

The contract emits print events for key operations:

### `treasure-transfer`
```clarity
{type: "treasure-transfer", keeper: principal, recipient: principal, gold-amount: uint, scroll: (optional (buff 34))}
```

### `treasure-forged`
```clarity
{type: "treasure-forged", recipient: principal, gold-amount: uint}
```

### `treasure-melted`
```clarity
{type: "treasure-melted", keeper: principal, gold-amount: uint}
```

### `guardian-transfer`
```clarity
{type: "guardian-transfer", keeper: principal, guardian: principal, recipient: principal, gold-amount: uint}
```

### `guardian-appointed`
```clarity
{type: "guardian-appointed", keeper: principal, guardian: principal, gold-amount: uint}
```

## Usage Examples

### Basic Transfer
```clarity
(contract-call? .dragon-gold transfer u1000000 tx-sender 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 none)
```
Transfers 1 DGOLD (1,000000 with 6 decimals) to another address.

### Approve Guardian
```clarity
(contract-call? .dragon-gold approve 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 u5000000)
```
Allows the guardian to spend up to 5 DGOLD on your behalf.

### Guardian Transfer
```clarity
(contract-call? .dragon-gold transfer-from u2000000 'SPKEEPER... 'SPRECIPIENT...)
```
Guardian transfers 2 DGOLD from keeper to recipient.

### Burn Tokens
```clarity
(contract-call? .dragon-gold burn u1000000)
```
Burns 1 DGOLD from your vault.

### Mint Tokens (Dragon Lord Only)
```clarity
(contract-call? .dragon-gold mint u1000000 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```
Dragon Lord mints 1 DGOLD to the specified address.

## Security Considerations

1. **Dragon Lord Powers:** The contract deployer has unlimited minting rights. This is a centralized privilege.
2. **No Pause Mechanism:** Transfers cannot be paused once the contract is deployed.
3. **Allowance Pattern:** Standard ERC-20 style allowance with similar security considerations.
4. **Immutable Owner:** The dragon lord (owner) is set at deployment and cannot be changed.

## Deployment

1. Deploy the contract to Stacks blockchain
2. The deployer becomes the `dragon-lord`
3. Initial supply is automatically allocated to the dragon lord
4. Token is immediately tradeable and SIP-010 compliant

## Testing

Recommended test scenarios:

- ✅ Transfer between accounts
- ✅ Transfer with insufficient balance (should fail)
- ✅ Approve and transfer-from workflow
- ✅ Transfer-from exceeding allowance (should fail)
- ✅ Mint by dragon lord
- ✅ Mint by non-owner (should fail)
- ✅ Burn tokens
- ✅ Burn exceeding balance (should fail)
- ✅ Query all getter functions

## Integration

DragonGold implements the SIP-010 trait, making it compatible with:

- Decentralized exchanges (DEXs)
- Wallet applications
- DeFi protocols
- NFT marketplaces (as payment)
- Any platform supporting SIP-010 tokens
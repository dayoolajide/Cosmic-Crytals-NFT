# Cosmic Crystals NFT Smart Contract

A Clarity smart contract for minting mystical space-themed crystal NFTs on the Stacks blockchain. Each crystal features unique cosmic properties and traits generated algorithmically at mint time.

## 🚀 Features

- **Dynamic NFT Generation**: Each crystal has randomly generated properties (surface, core, size, energy type, tier) and features (luminous, pure, fractures)
- **Priority List System**: Discounted minting for whitelisted addresses
- **Built-in Royalties**: 5% creator fees on secondary sales
- **Admin Controls**: Comprehensive management functions for contract owner
- **Reveal Mechanism**: Collection can be hidden until reveal
- **Capped Supply**: Maximum 1,000 crystals can be forged

## 📊 Crystal Properties

### Properties
- **Surface**: Smooth, Rough, Polished, Fractured, Crystalline
- **Core**: Plasma, Void, Light, Energy, Hollow  
- **Size**: 20-30 units (randomly generated)
- **Energy**: Neutral, Solar, Lunar, Stellar, Quantum
- **Tier**: Common, Uncommon, Rare, Epic, Legendary

### Features (Boolean Traits)
- **Luminous**: 30% probability - crystal glows with inner light
- **Pure**: 10% probability - perfect crystal structure
- **Fractures**: 50% probability - contains mystical fracture lines

## 💰 Pricing

- **Regular Forging**: 0.5 STX per crystal
- **Priority Forging**: 0.25 STX per crystal (for priority list members)
- **Creator Royalty**: 5% on secondary sales

## 🔧 Public Functions

### Minting Functions
- `forge-crystal()` - Mint a crystal at regular price
- `priority-forge()` - Mint at discounted price (priority list only)

### Transfer Function
- `transfer-crystal(crystal-id, from, to)` - Transfer with automatic royalty payment

### Read Functions
- `get-latest-crystal-id()` - Get the current total supply
- `get-crystal-owner(crystal-id)` - Get owner of specific crystal
- `get-crystal-properties(crystal-id)` - Get crystal's properties
- `get-crystal-features(crystal-id)` - Get crystal's boolean traits
- `is-priority-member(wallet)` - Check if address is on priority list

## 🛠️ Admin Functions (Creator Only)

### Price Management
- `set-forge-price(updated-price)` - Update regular minting price
- `set-priority-forge-price(updated-price)` - Update priority minting price
- `set-creator-fee-percent(updated-percent)` - Adjust royalty percentage (max 100%)

### Priority List Management
- `add-priority-member(wallet)` - Add address to priority list
- `remove-priority-member(wallet)` - Remove address from priority list

### Collection Management
- `set-metadata-uri(updated-metadata-uri)` - Update base metadata URI
- `unveil-collection()` - Reveal the collection
- `withdraw-earnings()` - Withdraw contract balance to creator

## 📝 Contract Variables

```clarity
crystal-counter: uint          // Current number of minted crystals
forge-price: uint             // Regular minting price (default: 0.5 STX)
max-crystals: uint            // Maximum supply (1,000)
metadata-uri: string          // Base URI for metadata
collection-unveiled: bool     // Whether collection is revealed
priority-forge-price: uint    // Priority list price (default: 0.25 STX)
creator-fee-percent: uint     // Royalty percentage (default: 5%)
```

## 🚨 Error Codes

- `u101` - Collection complete (max supply reached)
- `u102` - Insufficient payment
- `u103` - Unauthorized (not owner)
- `u104` - Duplicate forge attempt
- `u105` - Not a priority member
- `u106` - Invalid crystal ID
- `u107` - Collection still hidden
- `u108` - Invalid percentage (over 100%)

## 🎯 Usage Example

```clarity
;; Forge a regular crystal
(contract-call? .cosmic-crystals forge-crystal)

;; Check crystal properties
(contract-call? .cosmic-crystals get-crystal-properties u1)

;; Transfer crystal (with automatic royalty)
(contract-call? .cosmic-crystals transfer-crystal u1 tx-sender 'SP1234...)
```

## 🔐 Security Features

- Owner-only administrative functions
- Balance checks before minting
- Supply cap enforcement  
- Priority list validation
- Automatic royalty calculation on transfers

## 📱 Integration

The contract is designed to work with:
- Stacks wallets (Hiro, Xverse, etc.)
- NFT marketplaces supporting Stacks
- dApps built on the Stacks ecosystem

## 🌟 Rarity Distribution

Traits are generated with the following probabilities:
- **Luminous**: 30% of crystals
- **Pure**: 10% of crystals  
- **Fractures**: 50% of crystals
- **Tier distribution**: Equal probability across all tiers
- **Other properties**: Equal distribution across options

---

*Contract created for the Stacks blockchain using Clarity smart contract language.*
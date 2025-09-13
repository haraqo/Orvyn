# Orvyn Smart Contract 🔮⚡

A decentralized magical gem mining and enchantment validation system built on the Stacks blockchain using Clarity smart contract language.

## Overview

Orvyn is a fantasy-themed decentralized application that allows users to establish magical crystal forges, cast enchantments, and earn rewards through a peer-validation system. Think of it as a blockchain-based magical crafting guild where enchanters collaborate to validate each other's magical work.

## Core Concepts

### 🏭 Crystal Forges
- **Forges** are magical workshops owned by individual enchanters
- Each forge requires a minimum mana investment of 1 STX to establish
- Forges accumulate wisdom levels through successful enchantments
- Forges can be sealed (deactivated) in emergencies

### 📜 Enchantment Scrolls
- **Enchantments** are magical spells cast by forge owners
- Each enchantment contains a unique spell essence (32-byte buffer)
- Enchantments require validation from other enchanters to be considered "blessed"
- Blessed enchantments earn treasure rewards for their casters

### ✨ Blessing System
- Enchanters can bless (validate) other enchanters' spells
- An enchantment becomes "blessed" after receiving 3+ validations
- Enchanters cannot bless their own enchantments
- Blessing others helps maintain an active, collaborative community

## Key Features

### 💎 Economic Model
- **Minimum Investment**: 1,000,000 microSTX (1 STX) to establish a forge
- **Enchantment Bounty**: 100,000 microSTX (0.1 STX) reward per blessed enchantment
- **Mana Infusion**: Forge owners can add more STX to increase their mana reserves

### 🛡️ Security & Governance
- **Archmage Role**: Contract deployer has emergency powers
- **Forge Sealing**: Emergency function to deactivate problematic forges
- **Anti-Gaming**: Enchanters cannot validate their own work
- **Cooldown Tracking**: System tracks last ritual times for activity monitoring

## Smart Contract Functions

### Public Functions

#### `establish-forge(mana-investment)`
Creates a new crystal forge for the caller.
- **Parameters**: `mana-investment` (uint) - Amount of STX to invest (minimum 1 STX)
- **Returns**: Forge rune ID (uint)
- **Requirements**: Minimum mana investment, caller must not already own a forge

#### `cast-enchantment(spell-essence)`
Casts a new enchantment spell from your forge.
- **Parameters**: `spell-essence` (buff 32) - Unique magical spell data
- **Returns**: Spell sigil ID (uint)
- **Requirements**: Must own an active forge

#### `bless-enchantment(spell-sigil, is-pure)`
Validates another enchanter's spell.
- **Parameters**: 
  - `spell-sigil` (uint) - ID of the enchantment to bless
  - `is-pure` (bool) - Whether the blessing is positive
- **Returns**: Success boolean
- **Requirements**: Active forge, cannot bless own spells, cannot double-bless

#### `claim-treasure(spell-sigil)`
Claims reward for a blessed enchantment.
- **Parameters**: `spell-sigil` (uint) - ID of blessed enchantment
- **Returns**: Success boolean
- **Requirements**: Must be spell caster, spell must be blessed, treasure not already claimed

#### `infuse-mana(additional-mana)`
Adds more STX to your forge's mana reserves.
- **Parameters**: `additional-mana` (uint) - Amount of STX to add
- **Returns**: Success boolean
- **Requirements**: Must own a forge, amount must be > 0

#### `seal-forge(forge-rune)`
Emergency function to deactivate a forge.
- **Parameters**: `forge-rune` (uint) - ID of forge to seal
- **Returns**: Success boolean
- **Requirements**: Must be Archmage or forge owner

### Read-Only Functions

#### `get-forge-info(forge-rune)`
Retrieves detailed information about a specific forge.

#### `get-enchanter-forge(enchanter)`
Gets forge information for a specific enchanter.

#### `get-enchantment-info(spell-sigil)`
Retrieves details about a specific enchantment.

#### `get-spell-blessing(spell-sigil, blessing-mage)`
Checks if a specific mage has blessed an enchantment.

#### `get-guild-stats()`
Returns overall system statistics.

#### `get-mana-vault(forge-rune)`
Gets mana reserve information for a forge.

#### `is-enchantment-blessed(spell-sigil)`
Checks if an enchantment has been blessed.

## Data Structures

### Crystal Forge
```clarity
{
  enchanter: principal,        // Forge owner
  mana-reserves: uint,         // STX invested
  wisdom-level: uint,          // Experience points
  is-awakened: bool,           // Active status
  creation-epoch: uint,        // Block height when created
  last-ritual: uint            // Last activity block
}
```

### Enchantment Scroll
```clarity
{
  caster: principal,           // Spell creator
  forge-rune: uint,           // Associated forge ID
  spell-essence: (buff 32),   // Unique spell data
  is-blessed: bool,           // Validation status
  blessing-count: uint,       // Number of blessings received
  ritual-time: uint,          // Creation block height
  treasure-claimed: bool      // Reward claim status
}
```

## Error Codes

- `u100` - ERR_ARCHMAGE_ONLY: Archmage-only function
- `u101` - ERR_CRYSTAL_NOT_FOUND: Resource not found
- `u102` - ERR_FORGE_EXISTS: Forge already exists or action already taken
- `u103` - ERR_INSUFFICIENT_MANA: Not enough mana/STX
- `u104` - ERR_INVALID_ENCHANTMENT: Invalid or unblessed enchantment
- `u105` - ERR_FORGE_DORMANT: Forge is sealed/inactive
- `u106` - ERR_FORBIDDEN_MAGIC: Unauthorized action
- `u107` - ERR_INVALID_MANA_AMOUNT: Invalid mana amount

## Getting Started

### Prerequisites
- Stacks wallet with STX balance
- Clarity-compatible development environment
- Understanding of Stacks blockchain concepts

### Deployment
1. Deploy the contract to Stacks blockchain
2. The deployer becomes the Archmage
3. Users can begin establishing forges and casting enchantments

### Basic Workflow
1. **Establish Forge**: Invest at least 1 STX to create your magical workshop
2. **Cast Enchantments**: Create spells using unique spell essence data
3. **Bless Others**: Validate other enchanters' work to earn community standing
4. **Claim Rewards**: Collect 0.1 STX bounties for blessed enchantments
5. **Grow Wisdom**: Accumulate experience through successful enchantments

## Use Cases

### Gaming & NFTs
- Fantasy game item validation system
- Magical crafting mechanics for blockchain games
- Community-driven content verification

### Peer Validation Networks
- Academic paper review systems
- Creative work validation platforms
- Quality assurance networks

### Decentralized Communities
- Skill-based reputation systems
- Collaborative validation mechanisms
- Token-incentivized peer review

## Security Considerations

- **Sybil Resistance**: Minimum investment requirement reduces fake accounts
- **Gaming Prevention**: Self-blessing prohibition prevents manipulation
- **Emergency Controls**: Archmage can seal problematic forges
- **Economic Incentives**: Rewards encourage honest participation

## Technical Notes

### Clarity Language Features Used
- Data variables and maps for state management
- Pattern matching with `match` and `unwrap!`
- Error handling with custom error codes
- Contract-to-contract calls with `as-contract`
- STX transfer functionality

### Optimization Considerations
- Efficient data structure design for gas optimization
- Minimal on-chain storage requirements
- Batch operations where possible
- Read-only functions for UI queries

## Contributing

This smart contract provides a solid foundation for magical validation systems. Potential enhancements:

- Multi-token support beyond STX
- Time-based forge decay mechanics
- Advanced blessing algorithms
- Integration with NFT standards
- Governance token implementation
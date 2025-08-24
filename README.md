# SustainVote

A decentralized voting system for sustainability initiative prioritization built on the Stacks blockchain using Clarity smart contracts.

## Overview

SustainVote empowers communities to propose, vote on, and prioritize sustainability initiatives in a transparent and decentralized manner. The platform ensures democratic participation while maintaining accountability through blockchain technology.

## Features

- **Proposal Creation**: Users can submit sustainability initiatives with detailed descriptions and categories
- **Democratic Voting**: Community members can vote for or against proposals during active voting periods
- **Weighted Voting Power**: Configurable voting power system for stakeholder representation
- **Time-Limited Voting**: Automatic voting period management (~1 week duration)
- **Proposal Finalization**: Automated result determination and status updates
- **Transparency**: All votes and proposals are recorded on-chain for complete transparency
- **Category-based Organization**: Proposals can be categorized for better organization
- **Result Tracking**: Comprehensive voting statistics and results

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity v2
- **Epoch**: 2.5
- **Block Time**: ~10 minutes (Stacks mainnet)
- **Voting Duration**: 1008 blocks (~1 week)

### Contract Architecture

- **Data Storage**: Maps for proposals, user votes, and voting power
- **Error Handling**: Comprehensive error codes for different failure scenarios
- **Access Control**: Owner-only functions for administrative tasks
- **State Management**: Automated proposal lifecycle management

## Installation

### Prerequisites

- [Clarinet CLI](https://docs.hiro.so/clarinet) installed
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Git](https://git-scm.com/)

### Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd SustainVote
   ```

2. **Navigate to the contract directory**
   ```bash
   cd SustainVote_contract
   ```

3. **Install dependencies**
   ```bash
   npm install
   ```

4. **Check contract syntax**
   ```bash
   clarinet check
   ```

5. **Run tests**
   ```bash
   clarinet test
   ```

## Usage Examples

### Creating a Proposal

```clarity
(contract-call? .SustainVote create-proposal 
  u"Solar Panel Installation" 
  u"Install solar panels on community buildings to reduce carbon footprint and energy costs"
  u"Energy")
```

### Voting on a Proposal

```clarity
;; Vote in favor of proposal #1
(contract-call? .SustainVote vote u1 true)

;; Vote against proposal #1
(contract-call? .SustainVote vote u1 false)
```

### Checking Proposal Details

```clarity
(contract-call? .SustainVote get-proposal u1)
```

### Finalizing a Proposal

```clarity
(contract-call? .SustainVote finalize-proposal u1)
```

## Contract Functions

### Public Functions

#### `create-proposal`
Creates a new sustainability initiative proposal.

**Parameters:**
- `title` (string-utf8 100): Proposal title
- `description` (string-utf8 500): Detailed description
- `category` (string-utf8 50): Initiative category

**Returns:** `(response uint uint)` - Proposal ID on success

#### `vote`
Cast a vote on an active proposal.

**Parameters:**
- `proposal-id` (uint): ID of the proposal to vote on
- `support` (bool): true for support, false for opposition

**Returns:** `(response bool uint)` - Success confirmation

#### `set-voting-power`
Set voting power for a user (owner-only function).

**Parameters:**
- `user` (principal): User's principal address
- `power` (uint): Voting power amount

**Returns:** `(response bool uint)` - Success confirmation

#### `finalize-proposal`
Finalize a proposal after the voting period ends.

**Parameters:**
- `proposal-id` (uint): ID of the proposal to finalize

**Returns:** `(response string-ascii uint)` - Final status ("approved" or "rejected")

### Read-Only Functions

#### `get-proposal`
Retrieve complete proposal details.

**Parameters:**
- `proposal-id` (uint): Proposal ID

**Returns:** Proposal object with all details

#### `get-user-vote`
Check how a specific user voted on a proposal.

**Parameters:**
- `proposal-id` (uint): Proposal ID
- `voter` (principal): Voter's address

**Returns:** Vote details or none

#### `get-voting-power`
Get a user's voting power (defaults to 1).

**Parameters:**
- `user` (principal): User's address

**Returns:** `uint` - Voting power amount

#### `get-total-proposals`
Get the total number of proposals created.

**Returns:** `uint` - Total proposal count

#### `is-voting-active`
Check if voting is still active for a proposal.

**Parameters:**
- `proposal-id` (uint): Proposal ID

**Returns:** `bool` - Active status

#### `get-proposal-results`
Get comprehensive voting results for a proposal.

**Parameters:**
- `proposal-id` (uint): Proposal ID

**Returns:** Results object with vote counts and outcome

## Error Codes

- `u100` - `ERR-NOT-AUTHORIZED`: Unauthorized access attempt
- `u101` - `ERR-PROPOSAL-NOT-FOUND`: Proposal doesn't exist
- `u102` - `ERR-ALREADY-VOTED`: User has already voted on this proposal
- `u103` - `ERR-VOTING-ENDED`: Voting period has ended
- `u104` - `ERR-INVALID-PROPOSAL`: Invalid proposal data

## Deployment Guide

### Local Development (Devnet)

1. **Start local devnet**
   ```bash
   clarinet integrate
   ```

2. **Deploy contract**
   ```bash
   clarinet deployments generate --devnet
   clarinet deployments apply --devnet
   ```

### Testnet Deployment

1. **Configure testnet settings**
   Edit `settings/Testnet.toml` with your testnet configuration.

2. **Deploy to testnet**
   ```bash
   clarinet deployments generate --testnet
   clarinet deployments apply --testnet
   ```

### Mainnet Deployment

1. **Configure mainnet settings**
   Edit `settings/Mainnet.toml` with production configuration.

2. **Deploy to mainnet**
   ```bash
   clarinet deployments generate --mainnet
   clarinet deployments apply --mainnet
   ```

## Security Notes

### Access Control
- Only the contract owner can set voting power for users
- All other functions are public but include appropriate validation

### Voting Integrity
- Users can only vote once per proposal
- Votes cannot be changed after submission
- Voting is only allowed during active periods

### Data Validation
- Proposal titles and descriptions cannot be empty
- All user inputs are validated before processing
- Error handling prevents invalid state transitions

### Best Practices
- Always verify proposal existence before voting
- Check voting period status before attempting to vote
- Use appropriate error handling in client applications
- Monitor block height for timing-sensitive operations

## Testing

The project includes a comprehensive test suite using Vitest and Clarinet SDK.

### Running Tests

```bash
# Run all tests
clarinet test

# Run with coverage
npm run test:coverage

# Run specific test file
clarinet test --filter="SustainVote"
```

### Test Structure

Tests cover:
- Proposal creation and validation
- Voting mechanics and restrictions
- Access control and authorization
- Error conditions and edge cases
- Result calculation and finalization

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

[Specify your license here]

## Support

For questions, issues, or contributions, please [open an issue](link-to-issues) or contact the development team.

---

**Built with ❤️ for a sustainable future**
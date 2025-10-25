# CarbonChain

A decentralized governance platform for emission reduction proposals and energy transition initiatives built on the Stacks blockchain using Clarity smart contracts.

## Overview

CarbonChain enables organizations and communities to create, vote on, and execute emission reduction proposals in a transparent and democratic manner. The platform features weighted voting power, time-bound voting periods, and on-chain governance for environmental initiatives.

## Features

- **Proposal Creation**: Create emission reduction proposals with specific targets measured in metric tons of CO2
- **Weighted Voting**: Members have customizable voting power for proportional representation
- **Time-Bound Voting**: Proposals have defined voting periods with start and end blocks
- **Democratic Governance**: Proposals pass when votes-for exceed votes-against
- **Proposal Execution**: Successful proposals can be executed after the voting period ends
- **Access Control**: Owner-controlled voting power assignment with proposer-level controls
- **Vote Tracking**: Transparent tracking of all votes and voting results
- **Proposal Management**: Cancel active proposals (proposer or owner only)

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Contract**: CarbonChain.clar

### Data Structures

#### Proposals
- `proposal-id`: Unique identifier (uint)
- `proposer`: Principal address of the proposal creator
- `title`: Proposal title (max 100 ASCII characters)
- `description`: Detailed description (max 500 ASCII characters)
- `emission-reduction-target`: Target in metric tons CO2 (uint)
- `voting-start`: Block height when voting begins
- `voting-end`: Block height when voting ends
- `votes-for`: Total votes in favor (weighted)
- `votes-against`: Total votes against (weighted)
- `executed`: Execution status (boolean)
- `active`: Active status (boolean)

#### Votes
- `proposal-id`: Reference to proposal
- `voter`: Principal address of voter
- `vote`: Vote direction (true = for, false = against)

#### Voting Power
- `member`: Principal address of member
- `power`: Voting power multiplier (uint, default: 1)

### Error Codes

- `u100`: Owner-only operation
- `u101`: Proposal not found
- `u102`: Already voted on this proposal
- `u103`: Proposal voting period ended
- `u104`: Proposal is still active
- `u105`: Unauthorized operation
- `u106`: Invalid parameters

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js v16 or higher
- npm or yarn package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CarbonChain
```

2. Install dependencies:
```bash
cd CarbonChain_contract
npm install
```

3. Verify the installation:
```bash
clarinet --version
```

## Usage Examples

### Deploy the Contract

```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Create a Proposal

```clarity
(contract-call? .CarbonChain create-proposal
  "Reduce Factory Emissions"
  "Install solar panels on Factory A to reduce emissions by 1000 metric tons CO2 annually"
  u1000
  u144  ;; voting duration in blocks (~24 hours)
)
```

### Set Voting Power (Owner Only)

```clarity
(contract-call? .CarbonChain set-voting-power
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  u10  ;; voting power multiplier
)
```

### Cast a Vote

```clarity
(contract-call? .CarbonChain cast-vote
  u0    ;; proposal-id
  true  ;; vote-for (true) or vote-against (false)
)
```

### Execute a Proposal

```clarity
(contract-call? .CarbonChain execute-proposal u0)
```

### Cancel a Proposal

```clarity
(contract-call? .CarbonChain cancel-proposal u0)
```

## Contract Functions Documentation

### Public Functions

#### `set-voting-power`
```clarity
(set-voting-power (member principal) (power uint))
```
Assigns voting power to a member. Only callable by contract owner.

**Parameters:**
- `member`: Principal address of the member
- `power`: Voting power multiplier

**Returns:** `(response bool uint)`

#### `create-proposal`
```clarity
(create-proposal
  (title (string-ascii 100))
  (description (string-ascii 500))
  (emission-reduction-target uint)
  (duration uint))
```
Creates a new emission reduction proposal.

**Parameters:**
- `title`: Proposal title (max 100 characters)
- `description`: Detailed description (max 500 characters)
- `emission-reduction-target`: Target CO2 reduction in metric tons
- `duration`: Voting period duration in blocks

**Returns:** `(response uint uint)` - Returns the new proposal ID on success

#### `cast-vote`
```clarity
(cast-vote (proposal-id uint) (vote-for bool))
```
Casts a vote on an active proposal. Each member can only vote once per proposal.

**Parameters:**
- `proposal-id`: The ID of the proposal to vote on
- `vote-for`: `true` to vote in favor, `false` to vote against

**Returns:** `(response bool uint)`

**Validations:**
- Proposal must be active
- Current block must be within voting period
- Voter must not have already voted

#### `execute-proposal`
```clarity
(execute-proposal (proposal-id uint))
```
Executes a proposal after voting ends. Only successful proposals (votes-for > votes-against) can be executed.

**Parameters:**
- `proposal-id`: The ID of the proposal to execute

**Returns:** `(response bool uint)`

**Requirements:**
- Voting period must have ended
- Proposal must not be already executed
- Proposal must have passed (more votes for than against)

#### `cancel-proposal`
```clarity
(cancel-proposal (proposal-id uint))
```
Cancels an active proposal. Only the proposer or contract owner can cancel.

**Parameters:**
- `proposal-id`: The ID of the proposal to cancel

**Returns:** `(response bool uint)`

### Read-Only Functions

#### `get-proposal`
```clarity
(get-proposal (proposal-id uint))
```
Retrieves all details for a specific proposal.

**Returns:** `(response (optional proposal) uint)`

#### `get-vote`
```clarity
(get-vote (proposal-id uint) (voter principal))
```
Retrieves the vote status for a specific voter on a proposal.

**Returns:** `(response (optional vote) uint)`

#### `get-voting-power`
```clarity
(get-voting-power (member principal))
```
Retrieves the voting power for a member (default: 1).

**Returns:** `(response uint uint)`

#### `get-proposal-count`
```clarity
(get-proposal-count)
```
Returns the total number of proposals created.

**Returns:** `(response uint uint)`

#### `has-proposal-passed`
```clarity
(has-proposal-passed (proposal-id uint))
```
Checks if a proposal has more votes for than against.

**Returns:** `(response bool uint)`

#### `get-vote-results`
```clarity
(get-vote-results (proposal-id uint))
```
Retrieves voting results for a proposal.

**Returns:**
```clarity
(response
  {
    votes-for: uint,
    votes-against: uint,
    total-votes: uint
  }
  uint)
```

## Development

### Run Tests

```bash
npm test
```

### Run Tests with Coverage

```bash
npm run test:report
```

### Watch Mode

```bash
npm run test:watch
```

### Project Structure

```
CarbonChain/
├── CarbonChain_contract/
│   ├── contracts/
│   │   └── CarbonChain.clar          # Main smart contract
│   ├── tests/                         # Test files
│   ├── package.json                   # Dependencies and scripts
│   └── tsconfig.json                  # TypeScript configuration
└── README.md                          # This file
```

## Deployment Guide

### Testnet Deployment

1. Configure your deployment settings in `deployments/default.devnet-plan.yaml`

2. Generate deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Review the generated plan and apply:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Update deployment configuration for mainnet

3. Generate mainnet deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review carefully and deploy:
```bash
clarinet deployments apply --mainnet
```

### Post-Deployment Steps

1. Verify contract deployment on blockchain explorer
2. Set initial voting power for founding members
3. Document the contract address for frontend integration
4. Monitor contract activity and gas usage

## Security Notes

### Access Control

- **Owner Privileges**: Only the contract owner can set voting power for members
- **Proposer Rights**: Proposers can cancel their own active proposals
- **Vote Integrity**: Each address can only vote once per proposal

### Best Practices

1. **Voting Power**: Carefully manage voting power assignments to maintain fair governance
2. **Proposal Duration**: Set appropriate voting periods based on proposal importance
3. **Validation**: Always validate proposal parameters before creation
4. **Execution**: Verify proposal outcomes before execution

### Known Limitations

- No vote withdrawal mechanism after casting
- Voting power changes do not affect already-cast votes
- No quorum requirement (proposals pass with any margin)
- No proposal amendment functionality

### Audit Recommendations

Before mainnet deployment, consider:
- Third-party security audit
- Formal verification of critical functions
- Testing edge cases with various voting scenarios
- Review of economic attack vectors

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with detailed description

## License

ISC

## Support

For questions, issues, or contributions, please open an issue on the project repository.

## Roadmap

Future enhancements under consideration:
- Quorum requirements for proposal validity
- Delegated voting functionality
- Proposal categories and filtering
- Integration with carbon credit verification systems
- Multi-signature proposal execution
- Automated emission tracking and verification

---

Built with Clarity on Stacks blockchain for a sustainable future.

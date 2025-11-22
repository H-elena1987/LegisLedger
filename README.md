# LegisLedger

A Clarity smart contract for tracking the lifecycle of legislative bills on the Stacks blockchain, including introduction, co-sponsorship, and status updates.

## Overview

Legis Ledger provides a transparent, immutable system for managing legislative bills on-chain. The contract enables authorized legislators to introduce bills, gather co-sponsors, and update bill status throughout the legislative process.

## Features

- **Legislative Registration**: Contract owner can add/remove authorized legislators
- **Bill Introduction**: Legislators can introduce new bills with metadata
- **Co-sponsorship**: Multiple legislators can co-sponsor bills
- **Status Tracking**: Track bills through various legislative stages
- **Immutable Records**: All bill data is stored on-chain with cryptographic hashes

## Contract Functions

### Admin Functions

#### `add-legislator`
Registers a principal as an authorized legislator.

**Parameters:**
- `legislator` (principal): The address to authorize

**Authorization:** Contract owner only

**Returns:** `(ok bool)`

```clarity
(contract-call? .legis-ledger add-legislator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### `remove-legislator`
Removes a principal's legislator authorization.

**Parameters:**
- `legislator` (principal): The address to deauthorize

**Authorization:** Contract owner only

**Returns:** `(ok bool)`

```clarity
(contract-call? .legis-ledger remove-legislator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Legislator Functions

#### `introduce-bill`
Introduces a new legislative bill.

**Parameters:**
- `title` (string-utf8 256): The bill's title
- `bill-text-hash` (buff 64): SHA-256 hash of the full bill text

**Authorization:** Registered legislators only

**Returns:** `(ok uint)` - The new bill ID

```clarity
(contract-call? .legis-ledger introduce-bill 
  u"Climate Action Bill 2025" 
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
```

#### `cosponsor-bill`
Adds the caller as a co-sponsor to an existing bill.

**Parameters:**
- `bill-id` (uint): The ID of the bill to co-sponsor

**Authorization:** Registered legislators only (excluding the original sponsor)

**Returns:** `(ok bool)`

```clarity
(contract-call? .legis-ledger cosponsor-bill u1)
```

#### `update-bill-status`
Updates the status of a bill through the legislative process.

**Parameters:**
- `bill-id` (uint): The ID of the bill to update
- `new-status` (string-ascii 20): The new status

**Valid Statuses:**
- `"introduced"` - Bill has been introduced
- `"in-committee"` - Bill is under committee review
- `"passed"` - Bill has passed
- `"failed"` - Bill has failed

**Authorization:** Registered legislators only

**Returns:** `(ok bool)`

```clarity
(contract-call? .legis-ledger update-bill-status u1 "in-committee")
```

### Read-Only Functions

#### `get-bill-details`
Retrieves complete information about a specific bill.

**Parameters:**
- `bill-id` (uint): The ID of the bill

**Returns:** `(optional bill-data)`

```clarity
(contract-call? .legis-ledger get-bill-details u1)
```

**Response Structure:**
```clarity
{
  id: uint,
  title: (string-utf8 256),
  sponsor: principal,
  introduction-block: uint,
  bill-text-hash: (buff 64),
  status: (string-ascii 20)
}
```

#### `is-legislator`
Checks if a principal is a registered legislator.

**Parameters:**
- `who` (principal): The address to check

**Returns:** `bool`

```clarity
(contract-call? .legis-ledger is-legislator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### `is-cosponsor`
Checks if a legislator is a co-sponsor of a specific bill.

**Parameters:**
- `bill-id` (uint): The bill ID
- `legislator` (principal): The legislator's address

**Returns:** `bool`

```clarity
(contract-call? .legis-ledger is-cosponsor u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### `get-bill-count`
Returns the total number of bills introduced.

**Returns:** `uint`

```clarity
(contract-call? .legis-ledger get-bill-count)
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u500 | `ERR-NOT-AUTHORIZED` | Caller is not authorized for this action |
| u501 | `ERR-BILL-NOT-FOUND` | The specified bill ID does not exist |
| u502 | `ERR-ALREADY-COSPONSOR` | Legislator is already a co-sponsor or the original sponsor |
| u503 | `ERR-NOT-A-LEGISLATOR` | Caller is not a registered legislator |
| u504 | `ERR-INVALID-STATUS-TRANSITION` | The status transition is not allowed |

## Data Structures

### Bills Map
Stores bill information indexed by bill ID.

```clarity
{
  id: uint,
  title: (string-utf8 256),
  sponsor: principal,
  introduction-block: uint,
  bill-text-hash: (buff 64),
  status: (string-ascii 20)
}
```

### Legislators Map
Tracks authorized legislators.

```clarity
principal => bool
```

### Cosponsors Map
Records co-sponsorship relationships.

```clarity
{bill-id: uint, legislator: principal} => bool
```

## Development

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) v0.31.1 or higher
- [Stacks CLI](https://docs.stacks.co/docs/command-line-interface)

### Testing

Run the contract checks:
```bash
clarinet check
```

Run unit tests:
```bash
clarinet test
```

### Deployment

1. Configure your deployment settings in `Clarinet.toml`
2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Security Considerations

1. **Authorization**: Only the contract owner can add/remove legislators
2. **Immutability**: Bill data cannot be deleted once created
3. **Hash Verification**: Bill text hashes enable off-chain verification
4. **Co-sponsor Validation**: Original sponsors cannot co-sponsor their own bills
5. **Block Height Recording**: All bills record their introduction block for temporal tracking

## Use Cases

- **Government Bodies**: Track official legislative processes
- **DAOs**: Manage proposal lifecycles transparently
- **Academic Institutions**: Document policy changes
- **Corporate Governance**: Record shareholder resolutions
- **Community Organizations**: Democratic decision-making

## Future Enhancements

Potential improvements for future versions:

- [ ] Voting mechanism for legislators
- [ ] Time-locked status transitions
- [ ] Bill amendment tracking
- [ ] Committee assignment system
- [ ] Quorum requirements
- [ ] Multi-signature approval workflows
- [ ] Bill categorization and tagging

## License

MIT License - See LICENSE file for details

## Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Make your changes with tests
4. Submit a pull request

## Support

For questions or issues:
- Open an issue on GitHub
- Review the [Clarity documentation](https://docs.stacks.co/clarity)
- Join the Stacks community on Discord

## Changelog

### v1.0.0 (Current)
- Initial release
- Bill introduction functionality
- Co-sponsorship system
- Status tracking
- Legislator management
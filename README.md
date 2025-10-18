# Meme Creation

An IP registry smart contract for internet meme creation timestamps and viral content ownership on the Stacks blockchain. This contract enables creators to register their memes with verifiable timestamps, track ownership, and maintain an immutable record of meme creation.

## Overview

The Meme Creation contract provides a decentralized solution for establishing provable ownership and creation timestamps for internet memes and viral content. By leveraging blockchain technology, creators can protect their intellectual property rights and maintain a transparent history of ownership transfers.

## Features

- **Meme Registration**: Register memes with titles and content hashes (IPFS or other identifiers)
- **Timestamp Verification**: Automatic blockchain-based timestamp recording using block height
- **Ownership Tracking**: Immutable ownership records with transfer capabilities
- **Duplicate Prevention**: Content hash verification to prevent duplicate registrations
- **Viral Score Tracking**: Track and update viral metrics for registered memes
- **Active Status Management**: Creators can activate/deactivate their memes
- **User Meme Association**: Track which memes are associated with each user
- **Content Registry**: Lookup memes by their content hash

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Data Structures

#### Memes Map
Stores comprehensive meme metadata:
- `creator`: Principal address of the original creator
- `title`: ASCII string (max 100 characters)
- `content-hash`: ASCII string (max 64 characters) for IPFS or content identifier
- `timestamp`: Block height at registration
- `viral-score`: Numerical metric for viral performance
- `is-active`: Boolean status flag

#### Meme Ownership Map
Tracks current ownership:
- `meme-id`: Unique identifier
- `owner`: Principal address of current owner

#### User Memes Map
Associates users with their memes:
- `user`: Principal address
- `meme-id`: Meme identifier
- `registered`: Boolean flag

#### Content Registry Map
Prevents duplicate content:
- `content-hash`: Unique content identifier
- `meme-id`: Associated meme ID
- `exists`: Boolean flag

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli) (optional, for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd meme-creation
```

2. Navigate to the contract directory:
```bash
cd meme-creation_contract
```

3. Install dependencies (if applicable):
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Register a New Meme

```clarity
(contract-call? .meme-creation register-meme
    "My Viral Cat Meme"
    "QmX7Kd3g8YnH5pR2mT9bZ4vC1wN6eQ8fJ3hL5nM2pS7tU4v")
```

Returns: `(ok u1)` - The meme ID

### Transfer Ownership

```clarity
(contract-call? .meme-creation transfer-ownership
    u1
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

Returns: `(ok true)` on success

### Update Viral Score

```clarity
(contract-call? .meme-creation update-viral-score
    u1
    u1000)
```

Returns: `(ok true)` on success

### Deactivate a Meme

```clarity
(contract-call? .meme-creation deactivate-meme u1)
```

Returns: `(ok true)` on success

### Query Meme Details

```clarity
(contract-call? .meme-creation get-meme u1)
```

Returns: Meme metadata or `none`

### Check Meme Owner

```clarity
(contract-call? .meme-creation get-meme-owner u1)
```

Returns: Owner principal or `none`

### Verify Content Exists

```clarity
(contract-call? .meme-creation content-exists
    "QmX7Kd3g8YnH5pR2mT9bZ4vC1wN6eQ8fJ3hL5nM2pS7tU4v")
```

Returns: `true` or `false`

### Get Total Meme Count

```clarity
(contract-call? .meme-creation get-meme-count)
```

Returns: `(ok uint)` - Total number of registered memes

## Contract Functions Documentation

### Public Functions

#### `register-meme`
```clarity
(define-public (register-meme
    (title (string-ascii 100))
    (content-hash (string-ascii 64)))
```
Registers a new meme with the provided title and content hash.

**Parameters:**
- `title`: Meme title (1-100 ASCII characters)
- `content-hash`: IPFS hash or content identifier (1-64 ASCII characters)

**Returns:** `(ok uint)` with the new meme ID, or error

**Errors:**
- `err-already-exists (u102)`: Content hash already registered
- `err-invalid-input (u104)`: Title or content hash is empty

**Access:** Public - any user can register memes

---

#### `transfer-ownership`
```clarity
(define-public (transfer-ownership
    (meme-id uint)
    (new-owner principal))
```
Transfers ownership of a meme to a new owner.

**Parameters:**
- `meme-id`: ID of the meme to transfer
- `new-owner`: Principal address of the new owner

**Returns:** `(ok true)` on success, or error

**Errors:**
- `err-not-found (u101)`: Meme does not exist
- `err-unauthorized (u103)`: Caller is not the current owner

**Access:** Current owner only

---

#### `update-viral-score`
```clarity
(define-public (update-viral-score
    (meme-id uint)
    (new-score uint))
```
Updates the viral score metric for a meme.

**Parameters:**
- `meme-id`: ID of the meme
- `new-score`: New viral score value

**Returns:** `(ok true)` on success, or error

**Errors:**
- `err-not-found (u101)`: Meme does not exist
- `err-unauthorized (u103)`: Caller is not the owner or creator

**Access:** Owner or creator only

---

#### `deactivate-meme`
```clarity
(define-public (deactivate-meme (meme-id uint))
```
Deactivates a meme, setting its active status to false.

**Parameters:**
- `meme-id`: ID of the meme to deactivate

**Returns:** `(ok true)` on success, or error

**Errors:**
- `err-not-found (u101)`: Meme does not exist
- `err-unauthorized (u103)`: Caller is not the creator

**Access:** Creator only

---

#### `reactivate-meme`
```clarity
(define-public (reactivate-meme (meme-id uint))
```
Reactivates a previously deactivated meme.

**Parameters:**
- `meme-id`: ID of the meme to reactivate

**Returns:** `(ok true)` on success, or error

**Errors:**
- `err-not-found (u101)`: Meme does not exist
- `err-unauthorized (u103)`: Caller is not the creator

**Access:** Creator only

---

### Read-Only Functions

#### `get-meme`
```clarity
(define-read-only (get-meme (meme-id uint)))
```
Retrieves complete metadata for a meme.

**Returns:** Meme data tuple or `none`

---

#### `get-meme-owner`
```clarity
(define-read-only (get-meme-owner (meme-id uint)))
```
Gets the current owner of a meme.

**Returns:** Owner principal or `none`

---

#### `is-user-meme`
```clarity
(define-read-only (is-user-meme (user principal) (meme-id uint)))
```
Checks if a user is associated with a meme.

**Returns:** `true` or `false`

---

#### `get-meme-by-content`
```clarity
(define-read-only (get-meme-by-content (content-hash (string-ascii 64))))
```
Looks up a meme by its content hash.

**Returns:** Content registry entry or `none`

---

#### `get-meme-count`
```clarity
(define-read-only (get-meme-count))
```
Returns the total number of registered memes.

**Returns:** `(ok uint)`

---

#### `content-exists`
```clarity
(define-read-only (content-exists (content-hash (string-ascii 64))))
```
Checks if content with the given hash has been registered.

**Returns:** `true` or `false`

---

#### `get-contract-owner`
```clarity
(define-read-only (get-contract-owner))
```
Returns the contract deployer's principal address.

**Returns:** `(ok principal)`

---

### Error Codes

- `u100`: `err-owner-only` - Operation restricted to contract owner
- `u101`: `err-not-found` - Requested meme does not exist
- `u102`: `err-already-exists` - Content hash already registered
- `u103`: `err-unauthorized` - Caller lacks permission for this operation
- `u104`: `err-invalid-input` - Invalid or empty input parameters

## Deployment Guide

### Local Development (Clarinet)

1. Start the local development environment:
```bash
clarinet integrate
```

2. Deploy to local devnet:
```bash
clarinet deploy --devnet
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Alternatively, use Stacks CLI:
```bash
stacks deploy contracts/meme-creation.clar \
  --network testnet \
  --private-key <your-private-key>
```

### Mainnet Deployment

1. Review and audit the contract thoroughly

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Deploy with appropriate gas settings:
```bash
clarinet deploy --mainnet
```

4. Verify the contract on a Stacks explorer

### Post-Deployment

1. Record the contract address
2. Test core functions with read-only calls
3. Perform test transactions with small amounts
4. Monitor contract activity and gas usage
5. Update frontend/integration code with the deployed address

## Security Notes

### Best Practices

- **Ownership Verification**: All ownership-dependent operations verify the caller's authorization
- **Duplicate Prevention**: Content hash uniqueness is enforced to prevent duplicate registrations
- **Input Validation**: Title and content hash inputs are validated for non-empty values
- **Immutable Timestamps**: Block height ensures tamper-proof timestamp records
- **Access Control**: Different functions have appropriate access restrictions (creator vs. owner vs. public)

### Considerations

- **Content Hash Integrity**: Ensure IPFS or content hashes are generated correctly before registration
- **Private Key Security**: Never expose private keys; use secure wallet integrations
- **Gas Costs**: Consider transaction costs when performing multiple operations
- **Ownership Transfers**: Transfers are irreversible; verify recipient addresses carefully
- **Creator vs Owner**: Note the distinction - creators can deactivate/reactivate, owners can transfer
- **Score Updates**: Viral scores can be manipulated by owners/creators; consider off-chain verification

### Audit Status

This contract has not undergone a formal security audit. Users should:
- Review the code thoroughly before deployment
- Test extensively on testnet before mainnet deployment
- Consider engaging professional auditors for production use
- Monitor for unexpected behavior or edge cases

### Known Limitations

- Content hash format is not validated beyond length
- Viral score updates are not rate-limited
- No mechanism for dispute resolution
- Ownership history beyond current owner is not tracked
- Maximum string lengths are fixed (100 chars for title, 64 for hash)

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## License

See LICENSE file for details.

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Resources

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/overview)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)
- [IPFS Documentation](https://docs.ipfs.io/) (for content hash generation)

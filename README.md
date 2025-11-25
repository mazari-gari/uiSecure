# uiSecure

A Clarity smart contract for the Stacks blockchain that enables designers and developers to register UI/UX design components as intellectual property assets, providing cryptographic proof of prior art against synthetic interface plagiarism.

## Overview

uiSecure provides an immutable, timestamped registry for UI/UX design components on the blockchain. By registering design elements with cryptographic hashes, creators establish verifiable proof of ownership and creation time, offering protection against plagiarism and unauthorized use of interface designs.

## Features

- **Component Registration**: Register UI/UX design components with cryptographic proof of ownership and timestamp
- **Hash-Based Verification**: Utilizes SHA-256 hashes to ensure component uniqueness and prevent duplicate registrations
- **Prior Art Protection**: Establishes on-chain proof of creation time to defend against plagiarism claims
- **Ownership Transfer**: Enables transfer of component ownership between principals
- **Prior Art Claims System**: Allows challenges to be filed against registered components with supporting evidence
- **Metadata Support**: Optional metadata URIs for linking to off-chain design assets and documentation
- **Owner Component Tracking**: Efficiently tracks all components registered by each owner
- **Immutable Timestamps**: Block height-based timestamps provide verifiable proof of registration time

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 3
- **Contract Version**: 1.0.0
- **Epoch**: Latest

### Data Structures

#### UI Components Map
Stores registered component information:
- `component-id`: Unique identifier (uint)
- `owner`: Principal address of the component owner
- `component-hash`: SHA-256 hash of the component (buff 32)
- `component-name`: ASCII string name (max 100 characters)
- `description`: UTF-8 description (max 500 characters)
- `component-type`: Component category (max 50 characters)
- `registered-at`: Block height at registration
- `metadata-uri`: Optional URI to off-chain metadata (max 256 characters)

#### Hash Registry
Prevents duplicate component registrations by mapping hashes to component IDs.

#### Owner Components Map
Enables efficient lookup of components by owner using an indexed structure.

#### Prior Art Claims Map
Records challenges filed against registered components:
- `claim-id`: Unique claim identifier
- `challenger`: Principal who filed the claim
- `challenged-component-id`: Target component ID
- `evidence-hash`: Hash of supporting evidence
- `claim-timestamp`: Block height when claim was filed
- `resolved`: Boolean status of claim resolution

### Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Component not found
- `u102`: Component hash already registered
- `u103`: Unauthorized operation
- `u104`: Invalid hash provided

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for contract interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd uiSecure
```

2. Navigate to the contract directory:
```bash
cd uiSecure_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract setup:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Registering a UI Component

```clarity
;; Register a button component design
(contract-call? .uiSecure register-component
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; component hash
    "Primary Action Button"                                              ;; component name
    u"A primary call-to-action button with gradient background"          ;; description
    "button"                                                             ;; component type
    (some "ipfs://QmX...")                                               ;; optional metadata URI
)
;; Returns: (ok u1) - component ID 1
```

### Checking Component Registration

```clarity
;; Verify if a hash is already registered
(contract-call? .uiSecure is-hash-registered
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)
;; Returns: true or false
```

### Retrieving Component Details

```clarity
;; Get component information by ID
(contract-call? .uiSecure get-component u1)
;; Returns component details including owner, hash, name, description, etc.

;; Get component by hash
(contract-call? .uiSecure get-component-by-hash
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
)
```

### Transferring Component Ownership

```clarity
;; Transfer ownership to another principal
(contract-call? .uiSecure transfer-component
    u1                                          ;; component ID
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; new owner principal
)
;; Returns: (ok true)
```

### Filing a Prior Art Claim

```clarity
;; Challenge a component registration with evidence
(contract-call? .uiSecure file-prior-art-claim
    u1                                                                   ;; challenged component ID
    0xabcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890  ;; evidence hash
)
;; Returns: (ok u1) - claim ID 1
```

### Updating Metadata URI

```clarity
;; Update the metadata URI for a component you own
(contract-call? .uiSecure update-metadata-uri
    u1                      ;; component ID
    "ipfs://QmNewHash..."   ;; new metadata URI
)
;; Returns: (ok true)
```

### Querying Owner Components

```clarity
;; Get total components owned by a principal
(contract-call? .uiSecure get-owner-component-count
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)
;; Returns: u3 (3 components)

;; Get component ID at specific index for an owner
(contract-call? .uiSecure get-owner-component-at-index
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u0  ;; first component
)
;; Returns: (some {component-id: u1})
```

### Verifying Registration Timestamp

```clarity
;; Get the block height when a component was registered
(contract-call? .uiSecure verify-registration-time u1)
;; Returns: (some u12345) - block height
```

## Contract Functions Documentation

### Public Functions

#### `register-component`
Registers a new UI/UX component on-chain.

**Parameters:**
- `component-hash` (buff 32): SHA-256 hash of the component
- `component-name` (string-ascii 100): Name of the component
- `description` (string-utf8 500): Detailed description
- `component-type` (string-ascii 50): Category or type of component
- `metadata-uri` (optional string-ascii 256): URI to off-chain metadata

**Returns:** `(ok uint)` - Component ID on success

**Access:** Public - Anyone can register components

---

#### `transfer-component`
Transfers ownership of a registered component to a new owner.

**Parameters:**
- `component-id` (uint): ID of the component to transfer
- `new-owner` (principal): Address of the new owner

**Returns:** `(ok true)` on success

**Access:** Component owner only

---

#### `file-prior-art-claim`
Files a challenge against a registered component with supporting evidence.

**Parameters:**
- `challenged-component-id` (uint): ID of the component being challenged
- `evidence-hash` (buff 32): Hash of the evidence supporting the claim

**Returns:** `(ok uint)` - Claim ID on success

**Access:** Public - Anyone can file claims

---

#### `update-metadata-uri`
Updates the metadata URI for a registered component.

**Parameters:**
- `component-id` (uint): ID of the component
- `new-uri` (string-ascii 256): New metadata URI

**Returns:** `(ok true)` on success

**Access:** Component owner only

---

### Read-Only Functions

#### `get-component`
Retrieves complete component information by ID.

**Parameters:**
- `component-id` (uint): Component identifier

**Returns:** `(optional {...})` - Component data or none

---

#### `get-component-by-hash`
Retrieves component information using its hash.

**Parameters:**
- `component-hash` (buff 32): Component hash

**Returns:** `(optional {...})` - Component data or none

---

#### `get-component-owner`
Returns the owner of a specific component.

**Parameters:**
- `component-id` (uint): Component identifier

**Returns:** `(optional principal)` - Owner address or none

---

#### `get-owner-component-count`
Returns the total number of components registered by an owner.

**Parameters:**
- `owner` (principal): Owner address

**Returns:** `uint` - Number of components owned

---

#### `get-owner-component-at-index`
Retrieves a component ID by owner and index position.

**Parameters:**
- `owner` (principal): Owner address
- `index` (uint): Index position (0-based)

**Returns:** `(optional {component-id: uint})` - Component ID or none

---

#### `get-prior-art-claim`
Retrieves information about a specific prior art claim.

**Parameters:**
- `claim-id` (uint): Claim identifier

**Returns:** `(optional {...})` - Claim data or none

---

#### `is-hash-registered`
Checks if a component hash is already registered.

**Parameters:**
- `component-hash` (buff 32): Hash to check

**Returns:** `bool` - true if registered, false otherwise

---

#### `get-total-components`
Returns the total number of registered components globally.

**Returns:** `(ok uint)` - Total component count

---

#### `get-total-claims`
Returns the total number of prior art claims filed.

**Returns:** `(ok uint)` - Total claim count

---

#### `verify-registration-time`
Returns the block height when a component was registered.

**Parameters:**
- `component-id` (uint): Component identifier

**Returns:** `(optional uint)` - Block height or none

---

## Deployment Guide

### Local Deployment (Devnet)

1. Start the local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contract uiSecure contracts/uiSecure.clar
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify and publish the contract source code for transparency

### Post-Deployment Verification

After deployment, verify the contract is functioning correctly:

```bash
# Check contract status
clarinet contract status <contract-address>.uiSecure

# Test a read-only function
clarinet contract call <contract-address>.uiSecure get-total-components
```

## Security Notes

### Best Practices

1. **Hash Generation**: Always use cryptographically secure hash functions (SHA-256) when generating component hashes. Ensure the hash represents the complete and final version of your component.

2. **Metadata Storage**: Store sensitive design files off-chain using decentralized storage (IPFS, Arweave) and reference them via metadata URIs. Never include private keys or sensitive data in metadata.

3. **Ownership Verification**: Always verify ownership before transferring components. Transfers are irreversible on-chain.

4. **Prior Art Evidence**: When filing claims, ensure evidence hashes are properly generated and correspond to verifiable off-chain documentation.

5. **Hash Uniqueness**: The contract prevents duplicate hash registration. If registration fails with error u102, your component hash already exists in the registry.

### Security Considerations

- **Immutability**: Registered component data (hash, name, description, type, registration time) is immutable. Only ownership and metadata URIs can be updated.

- **No Admin Functions**: The contract has no owner-privileged functions that could alter registered data, ensuring decentralization and trust.

- **Front-Running Protection**: Component registration is first-come-first-served based on transaction inclusion in blocks. Consider this when registering time-sensitive designs.

- **Claim Resolution**: The contract records claims but does not automatically resolve them. Dispute resolution should be handled off-chain or through a separate governance mechanism.

- **Gas Costs**: Registration and claim filing require transaction fees. Ensure sufficient STX balance before performing operations.

### Audit Status

This contract has not undergone a formal security audit. Users should:
- Review the contract code thoroughly
- Test extensively on testnet before mainnet use
- Consider professional audit services for high-value applications
- Report any vulnerabilities responsibly to the project maintainers

### Known Limitations

1. **Claim Resolution**: Claims are recorded but require off-chain arbitration or governance for resolution.

2. **Metadata Mutability**: Metadata URIs can be updated by owners. Verify metadata integrity independently.

3. **No Built-in Licensing**: The contract registers components but does not enforce usage licenses. Legal agreements should be managed separately.

4. **Storage Costs**: Large-scale registration requires consideration of blockchain storage costs and limitations.

## Use Cases

- **Design System Protection**: Register corporate design system components to establish prior art
- **Open Source UI Libraries**: Create verifiable attribution for open-source component contributions
- **Design Patents**: Supplement traditional patent applications with blockchain timestamps
- **Freelance Protection**: Protect freelance designers' work with immutable proof of creation
- **Design Competitions**: Establish fair timestamp-based submission verification
- **Interface Standards**: Document industry interface standards with on-chain provenance

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## License

This project is open source. Please review the LICENSE file for details.

## Support

For questions, issues, or feature requests:
- Open an issue on GitHub
- Review existing documentation
- Check the Clarity language documentation at [https://docs.stacks.co/clarity](https://docs.stacks.co/clarity)

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Special thanks to the Stacks community for their contributions to decentralized application development.

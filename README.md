# Access Manager

A centralized access control system for Sui Move smart contracts that provides role-based permissions as an alternative to the [capabilities pattern](https://move-book.com/programmability/capability/).

## Introduction

This repository proposes an alternative approach to access control in Sui Move smart contracts, designed for scenarios where you need a central authority system. While the capabilities pattern is excellent for many use cases, there are specific security considerations that make a centralized role-based system more suitable in certain situations.

### Why Not Capabilities Pattern?

Even though the capabilities pattern is very good and recommended for most cases, there are some security considerations that should be taken into account:

**Scenario 1: Capability Transfer Scam**

- You get scammed and sign a transaction that transfers your capability to a scammer's wallet
- In this case, you lose control of the object and cannot revoke the authority
- The scammer now has permanent access to your administrative functions

**Scenario 2: Soulbound Capabilities**

- You could mitigate the above issue by making the capability object soulbound and always linked to your address
- However, this sacrifices the flexibility of object transfer
- If your keys are stolen, you could call a revoke function, but then what's the difference from a central system?

### The Central Authority Solution

Considering the above issues, there are cases where a central authority system might be more suitable, and this is what this repository proposes.

**Benefits of the Central Authority Approach:**

- **Revocable Permissions**: The admin can revoke any role from any address at any time
- **Flexible Role Management**: Easy granting and revocation of roles without requiring object transfers
- **Multisig Safety**: The admin role can be held by a multisig wallet or other secure governance mechanism
- **Operational Roles**: You can create additional roles for operators, moderators, or any needed functionality
- **Immediate Control**: No need to wait for object transfers or complex revocation mechanisms

**How It Works:**

- **Core Structure**: Uses a shared `AccessManager` object with a table that stores hashed address-role pairs for efficient lookups
- **Role Management**: Provides methods to grant, revoke, and check roles using hash-based keys
- **Integration**: Import the access manager into your project, define role constants, and create protected functions that check roles before execution
- **Access Control**: Functions call `assert_has_role` to verify permissions and abort if the user lacks the required role

## Overview

This package implements a centralized access control system using a shared `AccessManager` object that stores role assignments in a table. The system allows for:

- Role-based access control
- Centralized permission management
- Easy role granting and revocation
- Efficient role checking using hash-based lookups

**Package Structure:**

- `sources/access_manager.move` - Core access manager implementation
- `sources/example.move` - Example usage and integration
- `tests/` - Comprehensive test suite

## Architecture

### Core Components

1. **AccessManager** (`sources/access_manager.move`)
   - A shared object that stores role assignments
   - Uses a table to map address-role pairs to boolean values
   - Provides functions for granting, revoking, and checking roles

### Example Implementation

The `example` module (`sources/example.move`) demonstrates how to integrate the access manager into a contract:

- Shows role-based function access control
- Includes admin functions for role management
- Provides a complete working example of the system

### Key Features

- **Centralized Control**: All access control is managed through a single shared object
- **Efficient Storage**: Uses hash-based keys for fast role lookups
- **Flexible Roles**: Supports arbitrary role IDs (u64)
- **Safe Operations**: Includes proper error handling and validation

## Usage

The `example` module demonstrates how to integrate the access manager into your smart contracts. Here's how to use it:

### 0. Add to Move.toml

Add the access manager as a dependency in your `Move.toml`:

```toml
[dependencies]
access_manager = { local = "../access_manager" }
```

### 1. Import the Access Manager

```move
use access_manager::access_manager::{Self, AccessManager};
```

### 2. Define Roles

Define your role constants that will be used throughout your contract:

```move
// === Constants ===
const ADMIN_ROLE: u64 = 1;
const CONTROLLER_ROLE: u64 = 2;
const MODERATOR_ROLE: u64 = 3;
// Add more roles as needed...
```

### 3. Create the Config Object

Create a struct that holds the access manager:

```move
// === Structs ===
public struct Config has key {
    id: UID,
    access_manager: AccessManager
}
```

### 4. Initialize the System

The example module automatically initializes the access control system when published. You can add instantiation on `init` function of your module:

```move
fun init(ctx: &mut TxContext) {
    // Create the access manager
    let mut access_manager = access_manager::create_access_manager(ctx);

    // Grant admin and controller roles to the deployer
    access_manager::grant_role(&mut access_manager, tx_context::sender(ctx), ADMIN_ROLE);
    access_manager::grant_role(&mut access_manager, tx_context::sender(ctx), CONTROLLER_ROLE);

    // Create and share the config object
    transfer::share_object(Config {
        id: object::new(ctx),
        access_manager
    });
}
```

### 5. Role-Based Function Access

Functions can be protected using role checks. First, define your error codes:

```move
// === Error Codes ===
const ENotAdmin: u64 = 0;
const ENotController: u64 = 1;
```

Then protect your functions:

```move
public entry fun controller_only(config: &mut Config, ctx: &mut TxContext) {
    access_manager::assert_has_role(
        &config.access_manager,
        tx_context::sender(ctx),
        CONTROLLER_ROLE,
        ENotController
    );
    // Function logic here...
}
```

### 6. Role Management

Admins can grant and revoke roles:

```move
// Grant a role to an address (admin only)
public entry fun grant_role_to_address(
    config: &mut Config,
    addr: address,
    role: u64,
    ctx: &mut TxContext
) {
    access_manager::assert_has_role(
        &config.access_manager,
        tx_context::sender(ctx),
        ADMIN_ROLE,
        ENotAdmin
    );
    access_manager::grant_role(&mut config.access_manager, addr, role);
}

// Revoke a role from an address (admin only)
public entry fun revoke_role_from_address(
    config: &mut Config,
    addr: address,
    role: u64,
    ctx: &mut TxContext
) {
    access_manager::assert_has_role(
        &config.access_manager,
        tx_context::sender(ctx),
        ADMIN_ROLE,
        ENotAdmin
    );
    access_manager::revoke_role(&mut config.access_manager, addr, role);
}
```

### 7. Role Checking

Check if an address has a specific role:

```move
// Simple role check
public fun has_role(config: &Config, addr: address, role: u64): bool {
    access_manager::has_role(&config.access_manager, addr, role)
}

// Assert role with custom error
access_manager::assert_has_role(
    &config.access_manager,
    tx_context::sender(ctx),
    ADMIN_ROLE,
    ENotAdmin
);
```

## API Reference

### AccessManager Functions

- `create_access_manager(ctx: &mut TxContext): AccessManager` - Creates a new access manager
- `grant_role(manager: &mut AccessManager, addr: address, role: u64)` - Grants a role to an address
- `revoke_role(manager: &mut AccessManager, addr: address, role: u64)` - Revokes a role from an address
- `has_role(manager: &AccessManager, addr: address, role: u64): bool` - Checks if an address has a role
- `assert_has_role(manager: &AccessManager, addr: address, role: u64, error_code: u64)` - Asserts that an address has a role, aborts if not
- `hash_address_and_value(addr: address, val: u64): vector<u8>` - Helper function to create hash keys
- `get_id(manager: &AccessManager): address` - Gets the ID of an access manager
- `destroy(manager: AccessManager)` - Destroys an access manager for cleanup

**Note**: All functions are `public(package)` and should be called from within your module.

### Example Module Functions

- `update_admin_owned_object(admin_object: &mut AdminOwnedObject, new_value: vector<u8>, ctx: &mut TxContext)` - Update admin-owned object
- `update_controller_owned_object(controller_object: &mut ControllerOwnedObject, new_value: vector<u8>, ctx: &mut TxContext)` - Update controller-owned object
- `grant_role_to_address(config: &mut Config, addr: address, role: u64, ctx: &mut TxContext)` - Grant a role (admin only)
- `revoke_role_from_address(config: &mut Config, addr: address, role: u64, ctx: &mut TxContext)` - Revoke a role (admin only)
- `has_role(config: &Config, addr: address, role: u64): bool` - Check if an address has a role
- `get_admin_owned_object_values(admin_object: &AdminOwnedObject): (string::String, u64)` - Get admin object values
- `get_controller_owned_object_values(controller_object: &ControllerOwnedObject): (string::String, u64)` - Get controller object values

## Testing

Run the test suite:

```bash
sui move test
```

The tests cover:

- Basic role granting and checking
- Multiple role assignments
- Role revocation
- Access control assertions
- Error handling
- Example module integration
- Admin and controller object operations

## Extensions

This system can be extended with:

- Role hierarchies
- Time-based role expiration
- Role-based resource limits
- Event emission for role changes
- Batch role operations

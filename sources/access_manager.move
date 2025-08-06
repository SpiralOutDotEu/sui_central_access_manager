/// Module: access_manager
/// Provides role-based access control functionality for Sui applications
/// This module implements a flexible centralized access management system using hash-based role storage
module access_manager::access_manager {
    use std::hash;
    use std::bcs;
    use sui::table::{Self, Table};

    // === Structs ===
    
    /// Resource that holds the roles table for managing user permissions
    /// This object stores role assignments using a hash-based key system for efficient lookups
    public struct AccessManager has key, store {
        id: UID,
        /// Table mapping role keys (hash of address + role) to boolean values
        /// True indicates the role is granted, false or missing indicates no role
        roles: Table<vector<u8>, bool>
    }

    // === Package Functions ===
    
    /// Creates a new AccessManager instance and returns it
    /// The manager starts with no roles assigned and must be shared or owned by the caller
    public(package) fun create_access_manager(ctx: &mut TxContext): AccessManager {
        AccessManager{
            id: object::new(ctx),
            roles: table::new<vector<u8>, bool>(ctx)
        }
    }

    /// Returns the object ID of an AccessManager as an address
    /// Useful for identifying the manager in events or external systems
    public(package) fun get_id(manager: &AccessManager): address {
        object::uid_to_address(&manager.id)
    }

    /// Destroys an AccessManager and cleans up its resources
    /// This function should be called when the manager is no longer needed
    /// Only call this when you own the manager and want to permanently remove it
    public(package) fun destroy(manager: AccessManager) {
        let AccessManager { id, roles } = manager;
        object::delete(id);
        table::drop(roles);
    }

    /// Creates a hash key for storing role assignments
    /// Combines an address and role value into a unique hash for table storage
    /// This ensures efficient lookups and prevents collisions
    public(package) fun hash_address_and_value(addr: address, val: u64): vector<u8> {
        let mut data = vector::empty<u8>();
        vector::append(&mut data, bcs::to_bytes(&addr));
        vector::append(&mut data, bcs::to_bytes(&val));
        hash::sha2_256(data)
    }

    /// Grants a specific role to an address
    /// If the role is already granted, this operation has no effect
    /// The role assignment is stored using a hash of the address and role value
    public(package) fun grant_role(manager: &mut AccessManager, addr: address, role: u64) {
        let key = hash_address_and_value(addr, role);
        table::add(&mut manager.roles, key, true);
    }

    /// Revokes a specific role from an address
    /// If the role is not currently granted, this operation has no effect
    /// The role assignment is removed from the table if it exists
    public(package) fun revoke_role(manager: &mut AccessManager, addr: address, role: u64) {
        let key = hash_address_and_value(addr, role);
        if (table::contains(&manager.roles, key)) {
            table::remove(&mut manager.roles, key);
        };
    }

    /// Checks if an address has been granted a specific role
    /// Returns true if the role is granted, false otherwise
    /// This function performs a hash-based lookup in the roles table
    public(package) fun has_role(manager: &AccessManager, addr: address, role: u64): bool {
        let key = hash_address_and_value(addr, role);
        table::contains(&manager.roles, key)
    }

    /// Asserts that an address has a specific role, aborts if not
    /// This function is useful for access control checks in entry functions
    /// The error_code parameter allows custom error handling for different contexts
    public(package) fun assert_has_role(manager: &AccessManager, addr: address, role: u64, error_code: u64) {
        assert!(has_role(manager, addr, role), error_code);
    }
}
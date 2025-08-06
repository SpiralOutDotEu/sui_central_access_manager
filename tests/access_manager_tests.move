#[test_only]
module access_manager::access_manager_tests;

use access_manager::access_manager;
use sui::test_scenario;

// === Constants ===
// Test addresses
const ADMIN: address = @0xA;
const USER1: address = @0xB;
const USER2: address = @0xC;

// Test roles
const ADMIN_ROLE: u64 = 1;
const USER_ROLE: u64 = 2;
const MODERATOR_ROLE: u64 = 3;

// === Test Functions ===
#[test]
fun test_grant_and_check_role() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create an AccessManager for testing
    let mut access_manager = access_manager::create_access_manager(test_scenario::ctx(&mut scenario));
    
    // Grant admin role to USER1
    access_manager::grant_role(&mut access_manager, USER1, ADMIN_ROLE);
    
    // Check if USER1 has admin role
    let has_role = access_manager::has_role(&access_manager, USER1, ADMIN_ROLE);
    assert!(has_role, 0);
    
    // Check that USER2 doesn't have admin role
    let has_role = access_manager::has_role(&access_manager, USER2, ADMIN_ROLE);
    assert!(!has_role, 1);
    
    // Clean up
    access_manager::destroy(access_manager);
    
    test_scenario::end(scenario);
}

#[test]
fun test_multiple_roles() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create an AccessManager for testing
    let mut access_manager = access_manager::create_access_manager(test_scenario::ctx(&mut scenario));
    
    // Grant multiple roles to USER1
    access_manager::grant_role(&mut access_manager, USER1, ADMIN_ROLE);
    access_manager::grant_role(&mut access_manager, USER1, USER_ROLE);
    access_manager::grant_role(&mut access_manager, USER1, MODERATOR_ROLE);
    
    // Check all roles
    assert!(access_manager::has_role(&access_manager, USER1, ADMIN_ROLE), 0);
    assert!(access_manager::has_role(&access_manager, USER1, USER_ROLE), 1);
    assert!(access_manager::has_role(&access_manager, USER1, MODERATOR_ROLE), 2);
    
    // Grant different roles to USER2
    access_manager::grant_role(&mut access_manager, USER2, USER_ROLE);
    
    // Check USER2's roles
    assert!(!access_manager::has_role(&access_manager, USER2, ADMIN_ROLE), 3);
    assert!(access_manager::has_role(&access_manager, USER2, USER_ROLE), 4);
    assert!(!access_manager::has_role(&access_manager, USER2, MODERATOR_ROLE), 5);
    
    // Clean up
    access_manager::destroy(access_manager);
    
    test_scenario::end(scenario);
}

#[test]
fun test_hash_function() {
    // Test the hash function directly
    let addr1 = @0x123;
    let role1 = 42;
    
    let hash1 = access_manager::hash_address_and_value(addr1, role1);
    let hash2 = access_manager::hash_address_and_value(addr1, role1);
    
    // Same input should produce same hash
    assert!(hash1 == hash2, 0);
    
    // Different inputs should produce different hashes
    let hash3 = access_manager::hash_address_and_value(addr1, 43);
    assert!(hash1 != hash3, 1);
    
    let hash4 = access_manager::hash_address_and_value(@0x124, role1);
    assert!(hash1 != hash4, 2);
}

#[test]
fun test_grant_and_revoke_role() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create an AccessManager for testing
    let mut access_manager = access_manager::create_access_manager(test_scenario::ctx(&mut scenario));
    
    // Grant admin role to USER1
    access_manager::grant_role(&mut access_manager, USER1, ADMIN_ROLE);
    
    // Check if USER1 has admin role
    let has_role = access_manager::has_role(&access_manager, USER1, ADMIN_ROLE);
    assert!(has_role, 0);
    
    // Revoke the role
    access_manager::revoke_role(&mut access_manager, USER1, ADMIN_ROLE);
    
    // Check that USER1 no longer has the role
    let has_role = access_manager::has_role(&access_manager, USER1, ADMIN_ROLE);
    assert!(!has_role, 1);
    
    // Clean up
    access_manager::destroy(access_manager);
    
    test_scenario::end(scenario);
}

#[test]
fun test_get_id() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create an AccessManager for testing
    let access_manager = access_manager::create_access_manager(test_scenario::ctx(&mut scenario));
    
    // Get the ID
    let id = access_manager::get_id(&access_manager);
    
    // The ID should be a valid address
    assert!(id != @0x0, 0);
    
    // Clean up
    access_manager::destroy(access_manager);
    
    test_scenario::end(scenario);
}

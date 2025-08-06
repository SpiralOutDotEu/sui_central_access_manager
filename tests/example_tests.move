#[test_only]
module access_manager::example_tests;

use access_manager::example;
use sui::test_scenario;
use std::string;

// === Constants ===
// Test addresses
const ADMIN: address = @0xA;
const USER1: address = @0xB;
const USER2: address = @0xC;

// Test roles
const ADMIN_ROLE: u64 = 1;
const OPERATOR_ROLE: u64 = 2;

// Error codes
const ENotAdmin: u64 = 0;
const ENotOperator: u64 = 1;

// === Test Functions ===
#[test]
fun test_admin_can_increment_counter() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create initialized config object (deployer has admin and operator roles)
    let mut config = example::create_initialized_config_for_testing(test_scenario::ctx(&mut scenario));
    
    // Grant admin role to USER1 using example module's function
    example::grant_role_to_address(&mut config, USER1, ADMIN_ROLE, test_scenario::ctx(&mut scenario));
    
    // Switch to USER1 context
    test_scenario::next_tx(&mut scenario, USER1);
    
    // USER1 (admin) should be able to increment counter
    example::increment_counter(&mut config, test_scenario::ctx(&mut scenario));
    
    // Verify the counter was incremented
    assert!(example::get_counter(&config) == 1, 0);
    
    // Clean up
    example::destroy_config_for_testing(config);
    
    test_scenario::end(scenario);
}

#[test]
#[expected_failure(abort_code = ENotAdmin, location = access_manager::access_manager)]
fun test_non_admin_cannot_increment_counter() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create initialized config object (deployer has admin and operator roles)
    let mut config = example::create_initialized_config_for_testing(test_scenario::ctx(&mut scenario));
    
    // Switch to USER1 context (who doesn't have admin role)
    test_scenario::next_tx(&mut scenario, USER1);
    
    // USER1 should NOT be able to increment counter
    example::increment_counter(&mut config, test_scenario::ctx(&mut scenario));
    
    // Clean up (this won't be reached due to expected failure, but needed for compilation)
    example::destroy_config_for_testing(config);
    
    test_scenario::end(scenario);
}

#[test]
fun test_operator_can_update_message() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create initialized config object (deployer has admin and operator roles)
    let mut config = example::create_initialized_config_for_testing(test_scenario::ctx(&mut scenario));
    
    // Grant operator role to USER1 using example module's function
    example::grant_role_to_address(&mut config, USER1, OPERATOR_ROLE, test_scenario::ctx(&mut scenario));
    
    // Switch to USER1 context
    test_scenario::next_tx(&mut scenario, USER1);
    
    // USER1 (operator) should be able to update message
    example::update_message(&mut config, b"New message from operator", test_scenario::ctx(&mut scenario));
    
    // Verify the message was updated
    assert!(example::get_message(&config) == string::utf8(b"New message from operator"), 0);
    
    // Clean up
    example::destroy_config_for_testing(config);
    
    test_scenario::end(scenario);
}

#[test]
#[expected_failure(abort_code = ENotOperator, location = access_manager::access_manager)]
fun test_non_operator_cannot_update_message() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create initialized config object (deployer has admin and operator roles)
    let mut config = example::create_initialized_config_for_testing(test_scenario::ctx(&mut scenario));
    
    // Switch to USER1 context (who doesn't have operator role)
    test_scenario::next_tx(&mut scenario, USER1);
    
    // USER1 should NOT be able to update message
    example::update_message(&mut config, b"Unauthorized message", test_scenario::ctx(&mut scenario));
    
    // Clean up (this won't be reached due to expected failure, but needed for compilation)
    example::destroy_config_for_testing(config);
    
    test_scenario::end(scenario);
}

#[test]
fun test_admin_can_increment_counter_multiple_times() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create initialized config object (deployer has admin and operator roles)
    let mut config = example::create_initialized_config_for_testing(test_scenario::ctx(&mut scenario));
    
    // Grant admin role to USER1 using example module's function
    example::grant_role_to_address(&mut config, USER1, ADMIN_ROLE, test_scenario::ctx(&mut scenario));
    
    // Switch to USER1 context
    test_scenario::next_tx(&mut scenario, USER1);
    
    // Increment counter multiple times
    example::increment_counter(&mut config, test_scenario::ctx(&mut scenario));
    example::increment_counter(&mut config, test_scenario::ctx(&mut scenario));
    example::increment_counter(&mut config, test_scenario::ctx(&mut scenario));
    
    // Verify the counter was incremented correctly
    assert!(example::get_counter(&config) == 3, 0);
    
    // Clean up
    example::destroy_config_for_testing(config);
    
    test_scenario::end(scenario);
}

#[test]
fun test_operator_can_update_message_multiple_times() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create initialized config object (deployer has admin and operator roles)
    let mut config = example::create_initialized_config_for_testing(test_scenario::ctx(&mut scenario));
    
    // Grant operator role to USER1 using example module's function
    example::grant_role_to_address(&mut config, USER1, OPERATOR_ROLE, test_scenario::ctx(&mut scenario));
    
    // Switch to USER1 context
    test_scenario::next_tx(&mut scenario, USER1);
    
    // Update message multiple times
    example::update_message(&mut config, b"First message", test_scenario::ctx(&mut scenario));
    example::update_message(&mut config, b"Second message", test_scenario::ctx(&mut scenario));
    
    // Verify the message was updated correctly
    assert!(example::get_message(&config) == string::utf8(b"Second message"), 0);
    
    // Clean up
    example::destroy_config_for_testing(config);
    
    test_scenario::end(scenario);
}

#[test]
fun test_admin_can_grant_roles() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create initialized config object (deployer has admin and operator roles)
    let mut config = example::create_initialized_config_for_testing(test_scenario::ctx(&mut scenario));
    
    // Grant admin role to USER1 using example module's function
    example::grant_role_to_address(&mut config, USER1, ADMIN_ROLE, test_scenario::ctx(&mut scenario));
    
    // Switch to USER1 context
    test_scenario::next_tx(&mut scenario, USER1);
    
    // USER1 (admin) should be able to grant roles
    example::grant_role_to_address(&mut config, USER2, OPERATOR_ROLE, test_scenario::ctx(&mut scenario));
    
    // Verify the role was granted
    assert!(example::has_role(&config, USER2, OPERATOR_ROLE), 0);
    
    // Clean up
    example::destroy_config_for_testing(config);
    
    test_scenario::end(scenario);
}

#[test]
#[expected_failure(abort_code = ENotAdmin, location = access_manager::access_manager)]
fun test_non_admin_cannot_grant_roles() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create initialized config object (deployer has admin and operator roles)
    let mut config = example::create_initialized_config_for_testing(test_scenario::ctx(&mut scenario));
    
    // Switch to USER1 context (who doesn't have admin role)
    test_scenario::next_tx(&mut scenario, USER1);
    
    // USER1 should NOT be able to grant roles
    example::grant_role_to_address(&mut config, USER2, OPERATOR_ROLE, test_scenario::ctx(&mut scenario));
    
    // Clean up (this won't be reached due to expected failure, but needed for compilation)
    example::destroy_config_for_testing(config);
    
    test_scenario::end(scenario);
}

#[test]
fun test_admin_can_revoke_roles() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create initialized config object (deployer has admin and operator roles)
    let mut config = example::create_initialized_config_for_testing(test_scenario::ctx(&mut scenario));
    
    // Grant admin role to USER1 and operator role to USER2 using example module's functions
    example::grant_role_to_address(&mut config, USER1, ADMIN_ROLE, test_scenario::ctx(&mut scenario));
    example::grant_role_to_address(&mut config, USER2, OPERATOR_ROLE, test_scenario::ctx(&mut scenario));
    
    // Verify USER2 has operator role initially
    assert!(example::has_role(&config, USER2, OPERATOR_ROLE), 0);
    
    // Switch to USER1 context
    test_scenario::next_tx(&mut scenario, USER1);
    
    // USER1 (admin) should be able to revoke roles
    example::revoke_role_from_address(&mut config, USER2, OPERATOR_ROLE, test_scenario::ctx(&mut scenario));
    
    // Verify the role was revoked
    assert!(!example::has_role(&config, USER2, OPERATOR_ROLE), 1);
    
    // Clean up
    example::destroy_config_for_testing(config);
    
    test_scenario::end(scenario);
}

#[test]
#[expected_failure(abort_code = ENotAdmin, location = access_manager::access_manager)]
fun test_non_admin_cannot_revoke_roles() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create initialized config object (deployer has admin and operator roles)
    let mut config = example::create_initialized_config_for_testing(test_scenario::ctx(&mut scenario));
    
    // Grant operator role to USER2 using example module's function
    example::grant_role_to_address(&mut config, USER2, OPERATOR_ROLE, test_scenario::ctx(&mut scenario));
    
    // Switch to USER1 context (who doesn't have admin role)
    test_scenario::next_tx(&mut scenario, USER1);
    
    // USER1 should NOT be able to revoke roles
    example::revoke_role_from_address(&mut config, USER2, OPERATOR_ROLE, test_scenario::ctx(&mut scenario));
    
    // Clean up (this won't be reached due to expected failure, but needed for compilation)
    example::destroy_config_for_testing(config);
    
    test_scenario::end(scenario);
}

#[test]
fun test_role_checking_function_works_correctly() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create initialized config object (deployer has admin and operator roles)
    let mut config = example::create_initialized_config_for_testing(test_scenario::ctx(&mut scenario));
    
    // Grant roles using example module's functions
    example::grant_role_to_address(&mut config, USER1, ADMIN_ROLE, test_scenario::ctx(&mut scenario));
    example::grant_role_to_address(&mut config, USER2, OPERATOR_ROLE, test_scenario::ctx(&mut scenario));
    
    // Test role checks using example module's has_role function
    assert!(example::has_role(&config, USER1, ADMIN_ROLE), 0);
    assert!(example::has_role(&config, USER2, OPERATOR_ROLE), 1);
    assert!(!example::has_role(&config, USER1, OPERATOR_ROLE), 2);
    assert!(!example::has_role(&config, USER2, ADMIN_ROLE), 3);
    
    // Clean up
    example::destroy_config_for_testing(config);
    
    test_scenario::end(scenario);
}

#[test]
fun test_view_functions_are_public() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create initialized config object (deployer has admin and operator roles)
    let config = example::create_initialized_config_for_testing(test_scenario::ctx(&mut scenario));
    
    // Test view functions
    assert!(example::get_counter(&config) == 0, 0);
    assert!(example::get_message(&config) == string::utf8(b"Test message"), 1);
    
    // Clean up
    example::destroy_config_for_testing(config);
    
    test_scenario::end(scenario);
}

#[test]
fun test_role_separation_admin_and_operator_have_different_permissions() {
    // Start a new scenario with admin
    let mut scenario = test_scenario::begin(ADMIN);
    
    // Create initialized config object (deployer has admin and operator roles)
    let mut config = example::create_initialized_config_for_testing(test_scenario::ctx(&mut scenario));
    
    // Grant admin role to USER1 and operator role to USER2 using example module's functions
    example::grant_role_to_address(&mut config, USER1, ADMIN_ROLE, test_scenario::ctx(&mut scenario));
    example::grant_role_to_address(&mut config, USER2, OPERATOR_ROLE, test_scenario::ctx(&mut scenario));
    
    // USER1 (admin) should be able to increment counter
    test_scenario::next_tx(&mut scenario, USER1);
    example::increment_counter(&mut config, test_scenario::ctx(&mut scenario));
    assert!(example::get_counter(&config) == 1, 0);
    
    // USER2 (operator) should be able to update message
    test_scenario::next_tx(&mut scenario, USER2);
    example::update_message(&mut config, b"Message from operator", test_scenario::ctx(&mut scenario));
    assert!(example::get_message(&config) == string::utf8(b"Message from operator"), 1);
    
    // Clean up
    example::destroy_config_for_testing(config);
    
    test_scenario::end(scenario);
} 
module access_manager::example {
    use access_manager::access_manager::{Self, AccessManager};
    use std::string;
    use sui::event;

    // === Constants ===
    /// Role identifier for admin users who can manage access and increment counter
    const ADMIN_ROLE: u64 = 1;
    /// Role identifier for operator users who can update messages
    const OPERATOR_ROLE: u64 = 2;

    // === Error Codes ===
    /// Error thrown when a user without admin role tries to perform admin-only operations
    const ENotAdmin: u64 = 0;
    /// Error thrown when a user without operator role tries to perform operator-only operations
    const ENotOperator: u64 = 1;

    // === Structs ===
    /// Main configuration object that manages access control and application state
    /// This object is shared and can be accessed by multiple users based on their roles
    public struct Config has key {
        id: UID,
        /// Access manager that controls role-based permissions
        access_manager: AccessManager,
        /// Counter value that can only be incremented by admin users
        counter: u64,
        /// Message that can be updated by operator users
        message: string::String
    }

    // === Events ===
    /// Emitted when the counter is incremented by an admin user
    public struct CounterUpdated has copy, drop {
        /// New counter value after increment
        counter: u64,
        /// Address of the user who performed the increment
        updated_by: address
    }

    /// Emitted when the message is updated by an operator user
    public struct MessageUpdated has copy, drop {
        /// New message content
        message: string::String,
        /// Address of the user who updated the message
        updated_by: address
    }

    // === Private Functions ===
    /// Initializes the module by creating the access manager and sharing the config object
    /// Grants admin and operator roles to the deployer address
    fun init(ctx: &mut TxContext) {
        // Create the access manager
        let mut access_manager = access_manager::create_access_manager(ctx);
        
        // Grant admin and operator roles to the deployer
        access_manager::grant_role(&mut access_manager, tx_context::sender(ctx), ADMIN_ROLE);
        access_manager::grant_role(&mut access_manager, tx_context::sender(ctx), OPERATOR_ROLE);

        // Create and share the main config object
        transfer::share_object(Config {
            id: object::new(ctx),
            access_manager,
            counter: 0,
            message: string::utf8(b"Initial message")
        });
    }

    // === Admin Functions ===
    
    /// Increments the counter value by 1
    /// Only users with admin role can call this function
    /// Emits a CounterUpdated event with the new value and sender address
    public entry fun increment_counter(
        config: &mut Config, // shared config object
        ctx: &mut TxContext // transaction context
    ) {
        // Check if sender has admin role
        access_manager::assert_has_role(
            &config.access_manager,
            tx_context::sender(ctx),
            ADMIN_ROLE,
            ENotAdmin
        );
        
        config.counter = config.counter + 1;
        
        event::emit(CounterUpdated {
            counter: config.counter,
            updated_by: tx_context::sender(ctx)
        });
    }

    /// Grants a specific role to an address
    /// Only users with admin role can call this function
    public entry fun grant_role_to_address(
        config: &mut Config, // shared config object
        addr: address, // address to grant role to
        role: u64, // role identifier to grant
        ctx: &mut TxContext // transaction context
    ) {
        access_manager::assert_has_role(
            &config.access_manager,
            tx_context::sender(ctx),
            ADMIN_ROLE,
            ENotAdmin
        );
        access_manager::grant_role(&mut config.access_manager, addr, role);
    }

    /// Revokes a specific role from an address
    /// Only users with admin role can call this function
    public entry fun revoke_role_from_address(
        config: &mut Config, // shared config object
        addr: address, // address to revoke role from
        role: u64, // role identifier to revoke
        ctx: &mut TxContext // transaction context
    ) {
        access_manager::assert_has_role(
            &config.access_manager,
            tx_context::sender(ctx),
            ADMIN_ROLE,
            ENotAdmin
        );
        access_manager::revoke_role(&mut config.access_manager, addr, role);
    }

    // === Operator Functions ===
    
    /// Updates the message content
    /// Only users with operator role can call this function
    /// Emits a MessageUpdated event with the new message and sender address
    public entry fun update_message(
        config: &mut Config, // shared config object
        new_message: vector<u8>, // new message content as bytes
        ctx: &mut TxContext // transaction context
    ) {
        // Check if sender has operator role
        access_manager::assert_has_role(
            &config.access_manager,
            tx_context::sender(ctx),
            OPERATOR_ROLE,
            ENotOperator
        );
        
        config.message = string::utf8(new_message);
        
        event::emit(MessageUpdated {
            message: config.message,
            updated_by: tx_context::sender(ctx)
        });
    }

    // === View Functions ===
    
    /// Checks if an address has a specific role
    /// Returns true if the address has the specified role, false otherwise
    public fun has_role(config: &Config, addr: address, role: u64): bool {
        access_manager::has_role(&config.access_manager, addr, role)
    }

    /// Returns the current counter value
    public fun get_counter(config: &Config): u64 {
        config.counter
    }

    /// Returns the current message content
    public fun get_message(config: &Config): string::String {
        config.message
    }

    // === Test Functions ===
    /// Creates a Config object for testing purposes
    /// Initializes the access manager and grants admin and operator roles to the deployer
    /// This function is only available in test mode
    #[test_only]
    public fun create_initialized_config_for_testing(ctx: &mut TxContext): Config {
        // Create the access manager
        let mut access_manager = access_manager::create_access_manager(ctx);
        
        // Grant admin and operator roles to the deployer (like init function does)
        access_manager::grant_role(&mut access_manager, tx_context::sender(ctx), ADMIN_ROLE);
        access_manager::grant_role(&mut access_manager, tx_context::sender(ctx), OPERATOR_ROLE);

        // Create and return the config object
        Config {
            id: object::new(ctx),
            access_manager,
            counter: 0,
            message: string::utf8(b"Test message")
        }
    }

    /// Destroys a Config object for testing cleanup
    /// This function is only available in test mode
    #[test_only]
    public fun destroy_config_for_testing(config: Config) {
        let Config { id, access_manager, counter: _, message: _ } = config;
        object::delete(id);
        access_manager::destroy(access_manager);
    }
}
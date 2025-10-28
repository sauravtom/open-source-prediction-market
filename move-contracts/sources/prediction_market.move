module prediction_market::simple_prediction_market {
    use std::signer;
    use std::string::String;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    use aptos_framework::timestamp;
    use aptos_framework::event::{Self, EventHandle};
    use aptos_framework::account;
    use aptos_std::table::{Self, Table};

    /// Error codes
    const ENOT_OWNER: u64 = 1;
    const EINVALID_DURATION: u64 = 2;
    const EEMPTY_OPTIONS: u64 = 3;
    const EMARKET_ENDED: u64 = 4;
    const EMARKET_RESOLVED: u64 = 5;
    const EINVALID_AMOUNT: u64 = 6;
    const EMARKET_NOT_ENDED: u64 = 7;
    const EINVALID_OUTCOME: u64 = 8;
    const EMARKET_NOT_RESOLVED: u64 = 9;
    const EALREADY_CLAIMED: u64 = 10;
    const EALREADY_INITIALIZED: u64 = 11;
    const ENOT_INITIALIZED: u64 = 12;

    /// Market outcome enum
    const OUTCOME_UNRESOLVED: u8 = 0;
    const OUTCOME_OPTION_A: u8 = 1;
    const OUTCOME_OPTION_B: u8 = 2;

    /// User shares for a specific market
    struct UserShares has store {
        option_a_shares: u64,
        option_b_shares: u64,
        has_claimed: bool,
    }

    /// Market structure
    struct Market has store {
        question: String,
        end_time: u64,
        outcome: u8,
        option_a: String,
        option_b: String,
        total_option_a_shares: u64,
        total_option_b_shares: u64,
        resolved: bool,
        user_shares: Table<address, UserShares>,
    }

    /// Global state
    struct PredictionMarketState has key {
        owner: address,
        market_count: u64,
        markets: Table<u64, Market>,
        market_created_events: EventHandle<MarketCreatedEvent>,
        shares_purchased_events: EventHandle<SharesPurchasedEvent>,
        market_resolved_events: EventHandle<MarketResolvedEvent>,
        claimed_events: EventHandle<ClaimedEvent>,
    }

    /// Events
    struct MarketCreatedEvent has drop, store {
        market_id: u64,
        question: String,
        option_a: String,
        option_b: String,
        end_time: u64,
    }

    struct SharesPurchasedEvent has drop, store {
        market_id: u64,
        buyer: address,
        is_option_a: bool,
        amount: u64,
    }

    struct MarketResolvedEvent has drop, store {
        market_id: u64,
        outcome: u8,
    }

    struct ClaimedEvent has drop, store {
        market_id: u64,
        user: address,
        amount: u64,
    }

    /// Initialize the contract - must be called first by the owner
    public entry fun initialize(account: &signer) {
        let account_addr = signer::address_of(account);
        assert!(!exists<PredictionMarketState>(account_addr), EALREADY_INITIALIZED);

        move_to(account, PredictionMarketState {
            owner: account_addr,
            market_count: 0,
            markets: table::new(),
            market_created_events: account::new_event_handle<MarketCreatedEvent>(account),
            shares_purchased_events: account::new_event_handle<SharesPurchasedEvent>(account),
            market_resolved_events: account::new_event_handle<MarketResolvedEvent>(account),
            claimed_events: account::new_event_handle<ClaimedEvent>(account),
        });
    }

    /// Create a new prediction market
    public entry fun create_market(
        account: &signer,
        question: String,
        option_a: String,
        option_b: String,
        duration: u64,
    ) acquires PredictionMarketState {
        let account_addr = signer::address_of(account);
        assert!(exists<PredictionMarketState>(account_addr), ENOT_INITIALIZED);
        
        let state = borrow_global_mut<PredictionMarketState>(account_addr);
        assert!(account_addr == state.owner, ENOT_OWNER);
        assert!(duration > 0, EINVALID_DURATION);

        let market_id = state.market_count;
        let end_time = timestamp::now_seconds() + duration;

        let market = Market {
            question: *&question,
            option_a: *&option_a,
            option_b: *&option_b,
            end_time,
            outcome: OUTCOME_UNRESOLVED,
            total_option_a_shares: 0,
            total_option_b_shares: 0,
            resolved: false,
            user_shares: table::new(),
        };

        table::add(&mut state.markets, market_id, market);
        state.market_count = market_id + 1;

        event::emit_event(&mut state.market_created_events, MarketCreatedEvent {
            market_id,
            question,
            option_a,
            option_b,
            end_time,
        });
    }

    /// Buy shares in a market
    public entry fun buy_shares(
        buyer: &signer,
        contract_address: address,
        market_id: u64,
        is_option_a: bool,
        amount: u64,
    ) acquires PredictionMarketState {
        assert!(exists<PredictionMarketState>(contract_address), ENOT_INITIALIZED);
        let buyer_addr = signer::address_of(buyer);
        
        let state = borrow_global_mut<PredictionMarketState>(contract_address);
        let market = table::borrow_mut(&mut state.markets, market_id);

        let current_time = timestamp::now_seconds();
        assert!(current_time < market.end_time, EMARKET_ENDED);
        assert!(!market.resolved, EMARKET_RESOLVED);
        assert!(amount > 0, EINVALID_AMOUNT);

        // Transfer tokens to the owner (who will hold the pool)
        coin::transfer<AptosCoin>(buyer, state.owner, amount);

        // Update user shares
        if (!table::contains(&market.user_shares, buyer_addr)) {
            table::add(&mut market.user_shares, buyer_addr, UserShares {
                option_a_shares: 0,
                option_b_shares: 0,
                has_claimed: false,
            });
        };

        let user_shares = table::borrow_mut(&mut market.user_shares, buyer_addr);
        
        if (is_option_a) {
            user_shares.option_a_shares = user_shares.option_a_shares + amount;
            market.total_option_a_shares = market.total_option_a_shares + amount;
        } else {
            user_shares.option_b_shares = user_shares.option_b_shares + amount;
            market.total_option_b_shares = market.total_option_b_shares + amount;
        };

        event::emit_event(&mut state.shares_purchased_events, SharesPurchasedEvent {
            market_id,
            buyer: buyer_addr,
            is_option_a,
            amount,
        });
    }

    /// Resolve a market
    public entry fun resolve_market(
        account: &signer,
        market_id: u64,
        outcome: u8,
    ) acquires PredictionMarketState {
        let account_addr = signer::address_of(account);
        assert!(exists<PredictionMarketState>(account_addr), ENOT_INITIALIZED);
        
        let state = borrow_global_mut<PredictionMarketState>(account_addr);
        assert!(account_addr == state.owner, ENOT_OWNER);

        let market = table::borrow_mut(&mut state.markets, market_id);
        
        let current_time = timestamp::now_seconds();
        assert!(current_time >= market.end_time, EMARKET_NOT_ENDED);
        assert!(outcome == OUTCOME_OPTION_A || outcome == OUTCOME_OPTION_B, EINVALID_OUTCOME);

        market.outcome = outcome;
        market.resolved = true;

        event::emit_event(&mut state.market_resolved_events, MarketResolvedEvent {
            market_id,
            outcome,
        });
    }

    /// Claim winnings from a resolved market
    public entry fun claim_winnings(
        user: &signer,
        owner: &signer,
        contract_address: address,
        market_id: u64,
    ) acquires PredictionMarketState {
        assert!(exists<PredictionMarketState>(contract_address), ENOT_INITIALIZED);
        let user_addr = signer::address_of(user);
        let owner_addr = signer::address_of(owner);
        
        let state = borrow_global_mut<PredictionMarketState>(contract_address);
        assert!(owner_addr == state.owner, ENOT_OWNER);
        
        let market = table::borrow_mut(&mut state.markets, market_id);

        assert!(market.resolved, EMARKET_NOT_RESOLVED);
        assert!(table::contains(&market.user_shares, user_addr), EINVALID_AMOUNT);

        let user_shares = table::borrow_mut(&mut market.user_shares, user_addr);
        assert!(!user_shares.has_claimed, EALREADY_CLAIMED);

        let payout = 0u64;
        let total_pool = market.total_option_a_shares + market.total_option_b_shares;

        if (market.outcome == OUTCOME_OPTION_A && user_shares.option_a_shares > 0) {
            // User won with Option A
            payout = (user_shares.option_a_shares * total_pool) / market.total_option_a_shares;
        } else if (market.outcome == OUTCOME_OPTION_B && user_shares.option_b_shares > 0) {
            // User won with Option B
            payout = (user_shares.option_b_shares * total_pool) / market.total_option_b_shares;
        };

        if (payout > 0) {
            user_shares.has_claimed = true;
            coin::transfer<AptosCoin>(owner, user_addr, payout);

            event::emit_event(&mut state.claimed_events, ClaimedEvent {
                market_id,
                user: user_addr,
                amount: payout,
            });
        };
    }

    #[view]
    /// Get shares balance for a user
    public fun get_shares_balance(
        contract_address: address,
        market_id: u64,
        user_addr: address,
    ): (u64, u64) acquires PredictionMarketState {
        let state = borrow_global<PredictionMarketState>(contract_address);
        let market = table::borrow(&state.markets, market_id);

        if (table::contains(&market.user_shares, user_addr)) {
            let user_shares = table::borrow(&market.user_shares, user_addr);
            (user_shares.option_a_shares, user_shares.option_b_shares)
        } else {
            (0, 0)
        }
    }

    #[view]
    /// Get market info
    public fun get_market_info(
        contract_address: address,
        market_id: u64,
    ): (String, u64, u8, String, String, u64, u64, bool) acquires PredictionMarketState {
        let state = borrow_global<PredictionMarketState>(contract_address);
        let market = table::borrow(&state.markets, market_id);

        (
            market.question,
            market.end_time,
            market.outcome,
            market.option_a,
            market.option_b,
            market.total_option_a_shares,
            market.total_option_b_shares,
            market.resolved,
        )
    }

    #[view]
    /// Get market count
    public fun get_market_count(contract_address: address): u64 acquires PredictionMarketState {
        let state = borrow_global<PredictionMarketState>(contract_address);
        state.market_count
    }
}
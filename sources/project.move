module net2dev_addr::ReferralNetwork {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    use std::option::{Self, Option};

    /// Struct representing a user's referral information
    struct ReferralInfo has store, key {
        referrer: Option<address>,  // Address of the user who referred this user
        total_referrals: u64,       // Total number of users referred by this user
        total_rewards: u64,         // Total rewards earned from referrals
    }

    /// Function to register a new user with an optional referrer
    public fun register_user(user: &signer, referrer: Option<address>) acquires ReferralInfo {
        let user_addr = signer::address_of(user);
        
        // Create referral info for the new user
        let referral_info = ReferralInfo {
            referrer,
            total_referrals: 0,
            total_rewards: 0,
        };
        move_to(user, referral_info);

        // If there's a referrer, update their referral count
        if (option::is_some(&referrer)) {
            let referrer_addr = option::extract(&mut referrer);
            if (exists<ReferralInfo>(referrer_addr)) {
                let referrer_info = borrow_global_mut<ReferralInfo>(referrer_addr);
                referrer_info.total_referrals = referrer_info.total_referrals + 1;
            };
        };
    }

    /// Function to reward a referrer when their referred user makes a purchase
    public fun reward_referrer(
        payer: &signer, 
        user_addr: address, 
        reward_amount: u64
    ) acquires ReferralInfo {
        let user_info = borrow_global<ReferralInfo>(user_addr);
        
        // Check if user has a referrer
        if (option::is_some(&user_info.referrer)) {
            let referrer_addr = *option::borrow(&user_info.referrer);
            
            // Transfer reward to referrer
            let reward = coin::withdraw<AptosCoin>(payer, reward_amount);
            coin::deposit<AptosCoin>(referrer_addr, reward);
            
            // Update referrer's total rewards
            let referrer_info = borrow_global_mut<ReferralInfo>(referrer_addr);
            referrer_info.total_rewards = referrer_info.total_rewards + reward_amount;
        };
    }
}
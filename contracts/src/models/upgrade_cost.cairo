use starknet::ContractAddress;
use stark_land::utils::random::random;

#[derive(Model, Copy, Drop, Serde, SerdeLen)]
struct UpgradeCost {
    #[key]
    map_id:u64,
    #[key]
    x: u64,
    #[key]
    y: u64,
    start_time: u64, // Start time of upgrade
    end_time: u64, // End time of upgrade
    target_level: u64, // Target level
    claimed: bool, // Whether this level has been claimed
}
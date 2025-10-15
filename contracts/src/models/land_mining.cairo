use starknet::ContractAddress;
use stark_land::utils::random::random;

// Land mining status
// Land can be farmland/gold mine/iron mine
// Used to record the last time mining/farming started
// Each time the user harvests, the time is updated to current time
#[derive(Model, Copy, Drop, Serde, SerdeLen)]
struct LandMining {
    #[key]
    map_id: u64,
    #[key]
    x: u64,
    #[key]
    y: u64,
    start_time:u64,
    // Mining position
    mined_x:u64,
    mined_y:u64
}

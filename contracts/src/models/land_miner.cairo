use starknet::ContractAddress;
use stark_land::utils::random::random;

//Used to represent that this land plot is being mined, such as gold mine/iron mine being mined
//If the mine is being mined, it cannot be mined by other miners
//1 mine can only accommodate one mining site
#[derive(Model, Copy, Drop, Serde, SerdeLen)]
struct LandMiner {
    #[key]
    map_id: u64,
    #[key]
    x: u64,
    #[key]
    y: u64,
    //Mining site address
    miner_x: u64,
    miner_y: u64,
}

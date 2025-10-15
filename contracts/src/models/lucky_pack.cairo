use starknet::ContractAddress;
use stark_land::utils::random::random;

#[derive(Model, Copy, Drop, Serde, SerdeLen)]
struct LuckyPack {
    #[key]
    map_id: u64,
    #[key]
    owner: ContractAddress,
    balance: u64, // Player's treasure box count
}
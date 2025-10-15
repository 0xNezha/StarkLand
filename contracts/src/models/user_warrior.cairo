use starknet::ContractAddress;

// Count player's warrior amount
#[derive(Model, Copy, Drop, Serde, SerdeLen)]
struct UserWarrior {
    #[key]
    map_id: u64,
    #[key]
    owner: ContractAddress,
    balance: u64,
}
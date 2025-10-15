use starknet::ContractAddress;

// Warriors can appear at base, appear at any land plot
#[derive(Model, Copy, Drop, Serde, SerdeLen)]
struct Warrior {
    #[key]
    map_id: u64,
    #[key]
    x: u64,
    #[key]
    y: u64,
    balance: u64,
}
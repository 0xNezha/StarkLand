use starknet::ContractAddress;
use stark_land::utils::random::random;

#[derive(Model, Copy, Drop, Serde, SerdeLen)]
struct Player {
    #[key]
    owner: ContractAddress,
    nick_name: felt252, // Player nickname
    joined_time: u64, // Join time (block timestamp)
}
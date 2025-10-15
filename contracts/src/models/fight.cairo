use starknet::ContractAddress;

//Attack calculation
#[derive(Model, Copy, Drop, Serde, SerdeLen)]
struct Fight {
    #[key]
    map_id: u64,
    #[key]
    owner: ContractAddress,
    total: u64, 
    out: u64, 
}

#[generate_trait]
impl FightImpl of FightTrait {

    fn win_rate(self: @Fight, my_warriors_num: u64, other_warriors_num: u64) -> u64 {

        // Win rate is fixed, determined by current number of troops
        my_warriors_num * 10000/ (my_warriors_num * 100 + other_warriors_num * 130)

        // Returns a number from 1-100, 40 represents 40% win rate, 80 represents 80%


    }
}

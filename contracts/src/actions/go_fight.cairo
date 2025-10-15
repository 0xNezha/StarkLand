use dojo::world::{IWorldDispatcher, IWorldDispatcherTrait};
use starknet::{ContractAddress, ClassHash};

// define the interface
#[starknet::interface]
trait IActions<TContractState> {
    fn execute(self: @TContractState, map_id: u64, troop_index: u64);
}

// dojo decorator
#[dojo::contract]
mod go_fight {
    use array::ArrayTrait;
    use box::BoxTrait;
    use traits::{Into, TryInto};
    use option::OptionTrait;
    use starknet::{ContractAddress, get_caller_address};
    use super::IActions;

    use stark_land::models::hbase::HBase;
    use stark_land::models::user_warrior::UserWarrior;
    use stark_land::models::warrior::Warrior;
    use stark_land::models::warrior_config::WarriorConfig;
    use stark_land::models::build_config::BuildConfig;
    use stark_land::models::troop::Troop;
    use stark_land::models::fort_owner::FortOwner;
    use stark_land::models::troop::TroopImpl;
    use stark_land::models::land::Land;
    use stark_land::models::land::LandTrait;
    use stark_land::models::land_owner::LandOwner;
    use stark_land::models::land_owner::LandOwnerTrait;

    use stark_land::utils::random::random;
    use debug::PrintTrait;

    // impl: implement functions specified in trait
    #[external(v0)]
    impl ActionsImpl of IActions<ContractState> {
        fn execute(self: @ContractState, map_id: u64, troop_index: u64) {
            let time_now: u64 = starknet::get_block_timestamp();
            // Access the world dispatcher for reading.
            let world = self.world_dispatcher.read();
            // Get the address of the current caller, possibly the player's address.
            let origin = get_caller_address();

            let mut land_owner = get!(world, (map_id, origin), LandOwner);
            let base = get!(world, (map_id, origin), HBase);
            let land = get!(world, (map_id, base.x, base.y), Land);
            let maxLand = LandOwnerTrait::land_max_amount(land.level);
            assert(land_owner.total < maxLand, 'exceed max land');

            // Get our troop sent based on troop_index
            let mut troop = get!(world, (map_id, origin, troop_index), Troop);
            assert(troop.start_time != 0, 'no troop');

            // Check if reached destination
            // Speed, time, distance - actual distance = actual speed * time
            let config = get!(world, map_id, WarriorConfig);
            let total_time = troop.distance * config.Troop_Speed;

            let build_config = get!(world,(map_id),BuildConfig);

            //at the end of the troop

            // Not reached
            assert((time_now - troop.start_time) > total_time, 'not reached, can not fight');

            assert(troop.balance > 0, 'no balance, can not fight');

            let mut land = get!(world, (map_id, troop.to_x, troop.to_y), Land);

            let mut x: u64 = troop.balance * 100;
            let mut y: u64 = 0;

            let mut total_y: u64 = 0;
            let mut total_x: u64 = x;

            let y_address: ContractAddress = land.owner;

            let mut isLand_None: u64 = 0;

            let owner = land.owner;

            let mut y_warrior = get!(world, (map_id, troop.to_x, troop.to_y), Warrior);

            let barbarians: u64 = LandTrait::land_barbarians(map_id, troop.to_x, troop.to_y);

            if (!owner.is_zero()) {
                assert(land.owner != origin, 'your land can not fight');
                // Get warriors - may have warriors or no warriors
                y = y_warrior.balance * 100;
                isLand_None = 1;

                total_y = y + barbarians * 100;
            } else {
                // If it's unowned land, get barbarian count
                isLand_None = 0;

                total_y = barbarians * 100;
            }

            // x troops, y troops, y actual attack power is y * 1.3
            // Win rate is x = x / (1.3*y + x), x casualties is [0, (1 - (x / (1.3*y + x))] random value * x
            // Win rate is y = 1.3*y / (1.3*y + x), y casualties is [0, (1 - (y / (1.3*y + x)) * y] random value * y
            // Higher win rate, fewer casualties

            let y_power: u64 = total_y * 130 / 100;

            let xr1: u128 = random(x * 99 + y + map_id * 17 + time_now) % 10_u128 + 1_u128;
            let xr2: u64 = xr1.try_into().unwrap();

            let mut random_loss_x: u64 = total_x
                * (y_power + xr2)
                * 100
                / (x + y_power + xr2)
                / 100;

            let mut random_loss_y: u64 = total_y * (x + xr2) * 100 / (x + y_power + xr2) / 100;

            total_x.print();
            total_y.print();

            random_loss_x.print();
            random_loss_y.print();

            total_x = total_x / 100;
            total_y = total_y / 100;

            random_loss_x = random_loss_x / 100;
            random_loss_y = random_loss_y / 100;

            if (random_loss_x <= 0) {
                random_loss_x = 1;
            }

            if (random_loss_y <= 0) {
                random_loss_y = 1;
            }

            if (random_loss_x >= total_x) {
                random_loss_x = total_x;
            }

            if (random_loss_y >= total_y) {
                random_loss_y = total_y;
            }

            total_x = total_x - random_loss_x;

            total_y = total_y - random_loss_y;

            troop.balance = total_x;

            troop.balance.print();

            // After one round, whoever has more troops remaining wins

            let win: u64 = 1;
            let lost: u64 = 2;

            let youzhu = 111;
            // Attacker wins
            if (total_x > total_y) {
                win.print();

                land.owner = troop.owner;
                let mut warrior = get!(world, (map_id, troop.to_x, troop.to_y), Warrior);

                warrior.balance = total_x;

                warrior.balance.print();

                // Delete troop
                troop.start_time = 0;

                x = x / 100;

                let mut user_warrior = get!(world, (map_id, origin), UserWarrior);

                user_warrior.balance = user_warrior.balance - (x - total_x);
                land_owner.total = land_owner.total + 1;
                // Update land and warrior info
                set!(world, (warrior, land_owner, land, user_warrior, troop));

                if (land.building == build_config.Build_Type_Fort) {
                    let mut fort_attacker = get!(world, (map_id, origin), FortOwner);
                    let mut fort_defender = get!(world, (map_id, land.owner), FortOwner);
                    fort_attacker.total = fort_attacker.total + 1;
                    fort_defender.total = fort_defender.total - 1;
                    set!(world, (fort_attacker, fort_defender));
                }

                if (isLand_None >= 1) {
                    youzhu.print();

                    // Owned land, initial troop count
                    y = y / 100;

                    // total_y remaining, barbarians barbarians, random_loss_y casualties

                    if (total_y >= barbarians) {
                        y_warrior.balance = total_y - barbarians;
                    } else {
                        y_warrior.balance = 0;
                    }

                    // Update current balance

                    let mut y_user_warrior = get!(world, (map_id, y_address), UserWarrior);
                    let mut y_user_land = get!(world, (map_id, y_address), LandOwner);

                    let y_base = get!(world, (map_id, y_address), HBase);

                    let mut y_base_warrior = get!(world, (map_id, y_base.x, y_base.y), Warrior);
                    // Update base troop count
                    y_base_warrior.balance = y_base_warrior.balance + y_warrior.balance;

                    y_user_warrior.balance = y_user_warrior.balance - (y - y_warrior.balance);
                    y_user_land.total = y_user_land.total - 1;

                    set!(world, (y_user_land, y_user_warrior, y_base_warrior));
                }
            } // Attack failed
            else {
                lost.print();
                // Return troop count
                let mut user_warrior = get!(world, (map_id, origin), UserWarrior);

                let mut balance = user_warrior.balance;

                balance.print();
                random_loss_x.print();

                x = x / 100;

                // Update troop count, deduct casualties
                user_warrior.balance = balance - (x - total_x);

                if (troop.balance == 0) {
                    troop.start_time = 0;
                }

                set!(world, (user_warrior, troop));

                if (isLand_None >= 1) {
                    youzhu.print();

                    y = y / 100;

                    if (total_y >= barbarians) {
                        y_warrior.balance = total_y - barbarians;
                    } else {
                        y_warrior.balance = 0;
                    }

                    // Update remaining troop count
                    let mut y_user_warrior = get!(world, (map_id, y_address), UserWarrior);
                    let balance = y_user_warrior.balance;

                    y_user_warrior.balance = y_user_warrior.balance + y_warrior.balance - y;

                    set!(world, (y_warrior, y_user_warrior));
                }
            }

            return ();
        }
    }
}

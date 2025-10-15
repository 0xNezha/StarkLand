#[derive(Model, Copy, Drop, Serde, SerdeLen)]
struct WarriorConfig {
    #[key]
    map_id: u64,

    //Training soldier cost and time
    Train_Food:u64,  
    Train_Gold:u64,
    Train_Iron:u64,
    Train_Time:u64,

    //Troop dispatch cost and time
    Troop_Food:u64,
    Troop_Gold:u64,
    Troop_Iron:u64,
    Troop_Speed:u64
}
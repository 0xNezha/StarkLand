#[derive(Model, Copy, Drop, Serde, SerdeLen)]
struct BuildConfig {
    #[key]
    map_id: u64,
    Land_Gold: u64, // Land property value for gold mine, default is 1
    Land_Iron: u64, // Land property value for iron mine, default is 3
    Land_Water: u64, // Land property value for water, default is 5
    Land_None: u64, // Land property value for buildable land, default is 6
    // 1==Base 4*4, 2==Farmland, 3==Iron Mine, 4==Gold Mine, 5==Camp
    Build_Type_Base: u64,
    Build_Type_Farmland: u64,
    Build_Type_IronMine: u64,
    Build_Type_GoldMine: u64,
    Build_Type_Camp: u64,
    Build_Type_Fort: u64,
}

#[derive(Model, Copy, Drop, Serde, SerdeLen)]
struct GlobalConfig {
    #[key]
    map_id: u64,
    MAX_MAP_X: u64,
    MAX_MAP_Y: u64,

    // Used as multiplier for all resources
    MULTIPLIER:u64,
}
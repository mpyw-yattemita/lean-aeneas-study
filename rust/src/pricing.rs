/// Price after a percentage discount. `percent` is expected to be 0..=100.
pub fn apply_discount(price: u32, percent: u32) -> u32 {
    price - price * percent / 100
}

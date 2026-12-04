pub struct Item {
    pub price: u32,
    pub qty: u32,
}

/// Sum of `price * qty` over all items.
// `&Vec` on purpose: Aeneas maps it to `alloc.vec.Vec`, which has ready-made lemmas.
#[allow(clippy::ptr_arg)]
pub fn cart_total(items: &Vec<Item>) -> u64 {
    let mut total: u64 = 0;
    let mut i = 0;
    while i < items.len() {
        let it = &items[i];
        total += it.price as u64 * it.qty as u64;
        i += 1;
    }
    total
}

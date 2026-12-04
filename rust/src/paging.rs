pub fn min_usize(a: usize, b: usize) -> usize {
    if a < b {
        a
    } else {
        b
    }
}

/// The half-open index range `[start, end)` of one page.
/// Pages are numbered from 0.
pub fn page_range(total: usize, page: usize, per_page: usize) -> (usize, usize) {
    let start = min_usize(page * per_page, total);
    let end = min_usize(start + per_page, total);
    (start, end)
}

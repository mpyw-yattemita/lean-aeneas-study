import Aeneas
import WebappLogic
open Aeneas Aeneas.Std Result

namespace webapp_logic

/-! # Paging: pages fit in the data and do not overlap

The proof has two layers, which is a common pattern:

1. Refinement: the Rust function computes the same numbers as a plain
   `Nat` function `pageRange`. Machine integers only appear here.
2. Properties: facts about `pageRange`, proved with plain math.
-/

/-- **Spec theorem for `webapp_logic::paging::min_usize`** -/
@[step]
theorem paging.min_usize.spec (a b : Usize) :
    paging.min_usize a b ⦃ (result : Usize) =>
      result.val = min a.val b.val ⦄ := by
  unfold paging.min_usize
  split <;> simp [WP.spec_ok] <;> scalar_tac

/-- The page range `[start, end)` as plain natural numbers. -/
def pageRange (total page perPage : Nat) : Nat × Nat :=
  let start := min (page * perPage) total
  (start, min (start + perPage) total)

/-- **Spec theorem for `webapp_logic::paging::page_range`**
If `page * per_page + per_page` fits in `usize`, the call succeeds and
computes `pageRange`. -/
@[step]
theorem paging.page_range.spec (total page per_page : Usize)
    (h : page.val * per_page.val + per_page.val ≤ Usize.max) :
    paging.page_range total page per_page ⦃ (start : Usize) (end_ : Usize) =>
      (start.val, end_.val) = pageRange total.val page.val per_page.val ⦄ := by
  unfold paging.page_range
  step as ⟨ i, h_i ⟩
  step as ⟨ start, h_start ⟩
  step as ⟨ i1, h_i1 ⟩
  step as ⟨ end_, h_end ⟩
  simp [WP.spec_ok, pageRange] <;> agrind

/-- A page lies inside `[0, total)` and holds at most `perPage` items. -/
theorem pageRange_bounds (total page perPage : Nat) :
    (pageRange total page perPage).1 ≤ (pageRange total page perPage).2 ∧
    (pageRange total page perPage).2 ≤ total ∧
    (pageRange total page perPage).2 - (pageRange total page perPage).1
      ≤ perPage := by
  simp only [pageRange]
  agrind

/-- Each page ends where the next one starts: no gaps and no overlaps. -/
theorem pageRange_adjacent (total page perPage : Nat) :
    (pageRange total page perPage).2 =
      (pageRange total (page + 1) perPage).1 := by
  simp only [pageRange, Nat.add_mul, Nat.one_mul]
  agrind

end webapp_logic

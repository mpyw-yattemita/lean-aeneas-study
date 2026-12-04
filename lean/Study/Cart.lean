import Aeneas
import WebappLogic
open Aeneas Aeneas.Std Result

namespace webapp_logic

/-! # Cart total: the loop computes the mathematical sum

Rust (`rust/src/cart.rs`) sums `price * qty` in a `while` loop. Aeneas
turns the loop into the recursive function `cart.cart_total_loop`.

The spec of a loop function is its loop invariant:
"the result is the running total plus the sum of the items not yet seen".
The proof follows the loop: one `step` per line of the body, then the
recursive call uses the spec itself. `termination_by` says why the
recursion ends: the number of remaining items shrinks.
-/

/-- `price * qty` of one item, as a natural number. -/
def cart.Item.subtotal (it : cart.Item) : Nat := it.price.val * it.qty.val

/-- Sum of the subtotals from index `i` to the end. -/
def sumFrom (l : List cart.Item) (i : Nat) : Nat :=
  ((l.drop i).map cart.Item.subtotal).sum

theorem sumFrom_of_lt (l : List cart.Item) (i : Nat) (h : i < l.length) :
    sumFrom l i = l[i].subtotal + sumFrom l (i + 1) := by
  -- `rw`, not `simp`: plain `simp` folds `l[i] :: l.drop (i + 1)` back
  -- into `l.drop i`, so it never makes progress.
  unfold sumFrom
  rw [List.drop_eq_getElem_cons h]
  simp only [List.map_cons, List.sum_cons]

theorem sumFrom_of_le (l : List cart.Item) (i : Nat) (h : l.length ≤ i) :
    sumFrom l i = 0 := by
  simp [sumFrom, List.drop_eq_nil_of_le h]

/-- **Spec theorem for the loop of `webapp_logic::cart::cart_total`**
If the final sum fits in `u64`, the loop adds the remaining subtotals. -/
@[step]
theorem cart.cart_total_loop.spec (items : alloc.vec.Vec cart.Item)
    (total : U64) (i : Usize)
    (h_i : i.val ≤ items.length)
    (h_no_overflow : total.val + sumFrom items.val i.val ≤ U64.max) :
    cart.cart_total_loop items total i ⦃ (result : U64) =>
      result.val = total.val + sumFrom items.val i.val ⦄ := by
  unfold cart.cart_total_loop
  -- Inline `let i1 := items.len()` so that `split` sees the `if`.
  simp only []
  split
  · -- Loop body: `i < items.len()`.
    have h_sum := sumFrom_of_lt items.val i.val (by scalar_tac)
    step as ⟨ it, h_it ⟩
    step as ⟨ p, h_p ⟩
    step as ⟨ q, h_q ⟩
    have h_sub : p.val * q.val = it.subtotal := by
      simp [cart.Item.subtotal, *]
    step as ⟨ s, h_s ⟩
    step as ⟨ total1, h_total1 ⟩
    step as ⟨ i1, h_i1 ⟩
    -- The recursive call: `step` uses this very theorem.
    step as ⟨ result, h_result ⟩
    agrind
  · -- Loop exit: no items left.
    simp [WP.spec_ok, sumFrom_of_le items.val i.val (by scalar_tac)]
termination_by items.length - i.val
decreasing_by scalar_decr_tac

/-- **Spec theorem for `webapp_logic::cart::cart_total`**
If the sum of all subtotals fits in `u64`, the call succeeds and returns it. -/
@[step]
theorem cart.cart_total.spec (items : alloc.vec.Vec cart.Item)
    (h_no_overflow : (items.val.map cart.Item.subtotal).sum ≤ U64.max) :
    cart.cart_total items ⦃ (result : U64) =>
      result.val = (items.val.map cart.Item.subtotal).sum ⦄ := by
  unfold cart.cart_total
  step as ⟨ result, h_result ⟩
  · simpa [sumFrom] using h_no_overflow
  · simpa [sumFrom] using h_result

end webapp_logic

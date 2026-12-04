import Aeneas
import WebappLogic
open Aeneas Aeneas.Std Result

namespace webapp_logic

/-! # Order status: no transition goes backwards

Rust (`rust/src/order.rs`) maps `(Status, Event)` to `Option<Status>`.
We give each status a rank and prove that every allowed transition
increases it. So an order can never return to an earlier status, and
it can change at most four times.
-/

/-- How far an order has progressed. -/
def order.Status.rank : order.Status → Nat
  | .Pending => 0
  | .Paid => 1
  | .Shipped => 2
  | .Delivered => 3
  | .Cancelled => 4

/-- **Spec theorem for `webapp_logic::order::transition`**
The call never fails, and an allowed transition increases the rank. -/
@[step]
theorem order.transition.spec (s : order.Status) (e : order.Event) :
    order.transition s e ⦃ (next : Option order.Status) =>
      match next with
      | none => True
      | some s' => s.rank < s'.rank ⦄ := by
  unfold order.transition
  -- 5 statuses × 4 events = 20 cases, each closed by computation.
  cases s <;> cases e <;> simp [WP.spec_ok, order.Status.rank]

/-- Cancelled is a final status: every event is rejected. -/
theorem order.transition_cancelled (e : order.Event) :
    order.transition .Cancelled e ⦃ (next : Option order.Status) =>
      next = none ⦄ := by
  unfold order.transition
  simp [WP.spec_ok]

/-- Delivered is a final status: every event is rejected. -/
theorem order.transition_delivered (e : order.Event) :
    order.transition .Delivered e ⦃ (next : Option order.Status) =>
      next = none ⦄ := by
  unfold order.transition
  simp [WP.spec_ok]

end webapp_logic

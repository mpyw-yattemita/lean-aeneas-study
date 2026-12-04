import Aeneas
import WebappLogic
open Aeneas Aeneas.Std Result

namespace webapp_logic

/-! # Pricing: a discount never raises the price

Rust (`rust/src/pricing.rs`):

```rust
pub fn apply_discount(price: u32, percent: u32) -> u32 {
    price - price * percent / 100
}
```

Every arithmetic step can fail in the Lean translation (overflow or
underflow is `fail`). So the spec has to say when the call succeeds.
The precondition `h_no_overflow` is the real finding here: a large price
times a large percent overflows `u32`.
-/

/-- **Spec theorem for `webapp_logic::pricing::apply_discount`**
With `percent ≤ 100` and no overflow in `price * percent`, the call succeeds
and the result is at most `price`. -/
@[step]
theorem pricing.apply_discount.spec (price : U32) (percent : U32)
    (h_percent : percent.val ≤ 100)
    (h_no_overflow : price.val * percent.val ≤ U32.max) :
    pricing.apply_discount price percent ⦃ (result : U32) =>
      result.val = price.val - price.val * percent.val / 100 ∧
      result.val ≤ price.val ⦄ := by
  unfold pricing.apply_discount
  -- `price * percent` succeeds because of `h_no_overflow`.
  step as ⟨ i, h_i ⟩
  -- `i / 100` cannot fail: the divisor is not zero.
  step as ⟨ i1, h_i1 ⟩
  -- `price - i1` needs `i1 ≤ price`, or it underflows.
  have h_le : price.val * percent.val ≤ price.val * 100 :=
    Nat.mul_le_mul_left _ h_percent
  have : i1.val ≤ price.val := by scalar_tac
  step as ⟨ result, h_result ⟩
  agrind

end webapp_logic

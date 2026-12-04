import Aeneas
import WebappLogic
open Aeneas Aeneas.Std Result

namespace webapp_logic

/-! # Authorization: exactly who may delete a document

Rust (`rust/src/authz.rs`):

```rust
match u.role {
    Role::Admin => true,
    Role::Member => d.owner_id == u.id && !d.locked,
    Role::Guest => false,
}
```

The spec is written as a policy, independent of the code: "allowed if and
only if admin, or the unlocked document's owner who is a member". A
reviewer can check the policy line without reading the implementation.
-/

/-- **Spec theorem for `webapp_logic::authz::can_delete`**
The call never fails, and it returns `true` exactly in the policy cases. -/
@[step]
theorem authz.can_delete.spec (u : authz.User) (d : authz.Doc) :
    authz.can_delete u d ⦃ (allowed : Bool) =>
      (allowed = true ↔
        u.role = .Admin ∨
        (u.role = .Member ∧ d.owner_id = u.id ∧ d.locked = false)) ⦄ := by
  unfold authz.can_delete
  cases h : u.role
  · -- Admin
    simp [WP.spec_ok]
  · -- Member: split on `d.owner_id = u.id`.
    simp only []
    split <;> simp [WP.spec_ok, *]
  · -- Guest
    simp [WP.spec_ok]

end webapp_logic

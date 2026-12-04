pub enum Role {
    Admin,
    Member,
    Guest,
}

pub struct User {
    pub id: u64,
    pub role: Role,
}

pub struct Doc {
    pub owner_id: u64,
    pub locked: bool,
}

/// Admins can delete anything. Members can delete their own unlocked docs.
pub fn can_delete(u: &User, d: &Doc) -> bool {
    match u.role {
        Role::Admin => true,
        Role::Member => d.owner_id == u.id && !d.locked,
        Role::Guest => false,
    }
}

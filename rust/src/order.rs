pub enum Status {
    Pending,
    Paid,
    Shipped,
    Delivered,
    Cancelled,
}

pub enum Event {
    Pay,
    Ship,
    Deliver,
    Cancel,
}

/// The next status, or `None` when the event is not allowed.
pub fn transition(s: Status, e: Event) -> Option<Status> {
    match (s, e) {
        (Status::Pending, Event::Pay) => Some(Status::Paid),
        (Status::Pending, Event::Cancel) => Some(Status::Cancelled),
        (Status::Paid, Event::Ship) => Some(Status::Shipped),
        // Refund before shipping.
        (Status::Paid, Event::Cancel) => Some(Status::Cancelled),
        (Status::Shipped, Event::Deliver) => Some(Status::Delivered),
        _ => None,
    }
}

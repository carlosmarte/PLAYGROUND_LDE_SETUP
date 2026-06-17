//! Integration test — exercises the crate exactly as a downstream consumer would.

#[test]
fn greets_through_public_api() {
    assert_eq!(demo::greet("world"), "Hello, world!");
}

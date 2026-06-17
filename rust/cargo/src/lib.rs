//! Tiny example library wired for the Rust local-dev + CI setup.

/// Returns a friendly greeting. An empty name defaults to `"world"`.
pub fn greet(name: &str) -> String {
    let name = if name.is_empty() { "world" } else { name };
    format!("Hello, {name}!")
}

#[cfg(test)]
mod tests {
    use super::greet;

    #[test]
    fn greet_default() {
        assert_eq!(greet(""), "Hello, world!");
    }

    #[test]
    fn greet_named() {
        assert_eq!(greet("Rust"), "Hello, Rust!");
    }
}

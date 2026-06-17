//! Command demo prints a greeting — gives `build` a real binary to produce.

use std::env;

fn main() {
    let name = env::args().nth(1).unwrap_or_default();
    println!("{}", demo::greet(&name));
}

import gleam/int

pub fn parse_cents_test() -> Int {
  case int.parse("12") {
    Ok(cents) -> cents
    Error(_) -> 0
  }
}

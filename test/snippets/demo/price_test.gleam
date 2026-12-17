import gleam/int.{parse}

pub fn parse_cents_test() -> Int {
  case parse("12") {
    Ok(cents) -> cents
    Error(_) -> 0
  }
}

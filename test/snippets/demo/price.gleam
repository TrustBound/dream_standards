pub type Currency {
  Euro
  Dollar
}

pub fn format_price(cents: Int, currency: Currency) -> String {
  case currency {
    Euro ->
      case cents < 0 {
        True -> "minus euro"
        False -> "euro"
      }
    Dollar -> "dollar"
  }
}

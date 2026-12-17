//// Prices as text for people.

/// The currency of a price.
pub type Currency {
  /// The euro.
  Euro
  /// The US dollar.
  Dollar
}

/// Formats a price in cents as text for people.
///
/// ```gleam
/// import price.{Euro, format_price}
///
/// format_price(-100, Euro)
/// // -> "minus euro"
/// ```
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

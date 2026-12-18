import dream_quality/rules/modules.{AnyPackage, set_internal_callers}
import dream_quality/standards.{
  type Standards, add_package, create_standards, set_rule,
}
import dream_standards.{create_dream_standards, no_internal_attribute}

/// The Dream standards, for a package whose @internal code another
/// package calls.
pub fn create_shop_standards() -> Standards {
  create_standards()
  |> add_package(create_dream_standards())
  |> set_rule(no_internal_attribute() |> set_internal_callers(AnyPackage))
}

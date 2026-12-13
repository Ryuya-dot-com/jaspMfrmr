.ratingStatus <- function(codes) {
  # Contrasts may carry several readiness reasons separated by a slash.
  describe <- function(code) {
    if (startsWith(code, "population_boundary_review:")) code <- "population_boundary_review"
    switch(code,
      provided = gettext("Estimate available"),
      inference_not_ready = gettext("Inference withheld"),
      cross_subset_link_unverified = gettext("A difference across disconnected groups cannot be estimated"),
      fixed_by_design = gettext("Fixed by design"),
      covariance_unavailable = gettext("The covariance could not be estimated"),
      nonpositive_or_unavailable_variance = gettext("The variance is nonpositive or unavailable"),
      conditional_normal_ability_interval = gettext("Conditional normal interval for the person measure"),
      unidentified_contrast = gettext("The assignments do not identify this contrast"),
      no_finite_contrast_mle = gettext("This contrast has no finite joint maximum likelihood estimate"),
      boundary_check_unavailable = gettext("The likelihood boundary could not be checked for this contrast"),
      contrast_invariant_covariance_unverified = gettext("The contrast is invariant but its covariance at the likelihood boundary is unverified"),
      conditional_normal_posterior_approximation = gettext("Conditional posterior interval (normal approximation)"),
      unavailable = gettext("Unavailable"),
      available = gettext("Available"),
      not_computed = gettext("Not calculated"),
      partially_available = gettext("Some pairs could be evaluated"),
      no_usable_model_pairs = gettext("No pairs had usable model probabilities"),
      refit_error = gettext("Refitting failed"),
      solver_error = gettext("The numerical solver failed"),
      quadrature_sensitivity_not_stable = gettext("Estimates changed with numerical integration accuracy"),
      repeated_rating_cells_require_review = gettext("Check repeated ratings of the same unit"),
      unmatched_anchor = gettext("An anchor level was absent from the data"),
      nonunit_observation_weights_inference_unvalidated = gettext("Inference is unverified for unequal observation weights"),
      population_assumption_linked = gettext("The comparison depends on the common person population assumption"),
      conditional_location_rank_deficient = gettext("The assignments do not identify all conditional locations"),
      optimizer_not_converged = gettext("The optimizer did not converge"),
      disconnected_design = gettext("The rating design contains disconnected groups"),
      factor_score_input = gettext("Check that ratings are numeric rubric scores"),
      population_location_rank_deficient = gettext("The model does not identify all population and facet locations"),
      structural_information_unavailable = gettext("The information matrix cannot support standard errors"),
      scale_weakly_identified = gettext("The scale is weakly identified"),
      nonfinite_calibration = gettext("Calibration returned a nonfinite value"),
      structural_likelihood_boundary = gettext("The likelihood reaches its optimum at a boundary"),
      structural_nonidentification = gettext("Some model parameters are unidentified"),
      structural_boundary_not_checked = gettext("The likelihood boundary could not be checked"),
      unobserved_step_category = gettext("Unobserved categories prevent estimation of all thresholds"),
      population_boundary_review = gettext("The population estimate requires a boundary check"),
      gettext("The engine could not verify this result"))
  }
  vapply(strsplit(as.character(codes), "/", fixed = TRUE), function(parts)
    paste(vapply(parts, describe, character(1)), collapse = "; "), character(1), USE.NAMES = FALSE)
}

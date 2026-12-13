"""Lean 4 in the oracle loop: Lean recomputes the arithmetic side and certifies exported data.

The gate fails, never skips, when `lake` is missing (install: https://github.com/leanprover/elan).
"""
import os
import shutil
import subprocess
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
LEAN = ROOT / "proof" / "langlands"


def lake() -> str:
    found = shutil.which("lake") or shutil.which("lake", path=str(Path.home() / ".elan" / "bin"))
    if not found:
        pytest.fail("lake not found: install elan (https://github.com/leanprover/elan); the Lean gate never skips")
    return found


@pytest.mark.slow
def test_exported_data_is_deterministic_and_current():
    r = subprocess.run(["python3", str(ROOT / "tools" / "export_lean_data.py"), "--check"], cwd=ROOT)
    assert r.returncode == 0, "proof/langlands/LanglandsOracles/Data*.lean is stale: run tools/export_lean_data.py"


@pytest.mark.slow
def test_lean_certificates_build():
    env = {**os.environ, "PATH": f"{Path.home() / '.elan' / 'bin'}:{os.environ.get('PATH', '')}"}
    r = subprocess.run([lake(), "build"], cwd=LEAN, capture_output=True, text=True, env=env)
    assert r.returncode == 0, r.stdout[-4000:] + r.stderr[-4000:]
    assert "sorry" not in r.stdout


@pytest.mark.slow
def test_lean_axiom_audit():
    """Every certificate depends on nothing beyond propext / Quot.sound: no sorry, no native_decide."""
    env = {**os.environ, "PATH": f"{Path.home() / '.elan' / 'bin'}:{os.environ.get('PATH', '')}"}
    r = subprocess.run([lake(), "env", "lean", "Audit.lean"], cwd=LEAN, capture_output=True, text=True, env=env)
    assert r.returncode == 0, r.stdout + r.stderr
    assert "sorryAx" not in r.stdout and "ofReduceBool" not in r.stdout, r.stdout
    assert "Classical.choice" not in r.stdout, r.stdout
    assert r.stdout.count("depends on axioms") + r.stdout.count("does not depend on any axioms") == 485
    # The complete trace theorem and every exceptional branch must be
    # present, not just an unchanged count of audited declarations.
    for name in (
        "pseudochar_finite_group_field", "pseudochar_finite_field_cases",
        "excursion_finite_group_field", "TraceRep.toGL2_mul", "finite_norm_surjective",
        "quadratic_reducible_descend", "quadratic_irreducible_descend",
        "conjugacy_descends", "split_reducible_unique",
        "repeated_unique", "nonsplit_unique",
        "Controls.nonsemisimple_same_trace_control",
        "Controls.nonprime_field_instance",
        "pseudochar_no_refutation", "trace_row_family_bound",
        "bounded_generator_saturation", "finite_probes_complete",
        "pseudochar_finitely_generated_field", "excursion_finitely_generated_field",
        "uniform_row_neighborhood", "compact_trace_row_cover", "rowGroup",
        "pseudochar_row_constant", "pseudochar_compact_continuous",
        "excursion_compact_continuous", "Controls.infinite_periodic_instance",
        "Controls.single_trace_not_row", "Controls.compact_infinite_instance",
        "Controls.periodic_not_discrete",
        "FiniteQuotientBasis.continuous_uniform_level", "finite_fiber_factor",
        "descended_trace2", "pseudochar_profinite_factor", "pseudochar_profinite_continuous",
        "excursion_profinite_continuous", "Controls.coarse_level_invalid",
        "Controls.actual_level_required", "Controls.profinite_c4_instance",
        "SquareZeroReduction.liftWitness", "modPowerTower", "normLift_correct",
        "SquareZeroTower.split_tower_realization", "SquareZeroTower.nonsplit_tower_realization",
        "SquareZeroTower.split_tower_continuous", "SquareZeroTower.nonsplit_tower_continuous",
        "SquareZeroReduction.liftConjugator", "SquareZeroTower.split_tower_unique",
        "nonsplit_tower_unique_pair", "SquareZeroTower.zero_pairing_tower_realization",
        "nonsplit_zero_pairing_tower", "split_adic_realization", "split_adic_unique",
        "nonsplit_adic_realization", "nonsplit_adic_unique", "compatible_character_sum",
        "AdicCounterexample.compatible_trace", "AdicCounterexample.residual_reducible",
        "AdicCounterexample.no_adic_integral_realization",
        "Controls.nonsplit_compatible_matrices", "Controls.lifted_conjugator_control",
        "Controls.split_zero_integral_control", "Controls.nonsplit_zero_integral_control",
        "weighted_norm_realization", "companion_trace_norm_necessary",
        "weighted_square_scaled_realization", "weighted_adic_norm_realization",
        "primitive_norm_residue", "scaled_norm_lift",
        "NonunitControls.mod9_norm_excludes_three", "NonunitControls.mod27_realization",
        "div_mod_product_pos", "stripUniformizer", "strip_mul_uniformizer",
        "strip_uniformizer_mul", "witnessed_uniformizer_factor", "witnessed_uniformizer_first",
        "witnessed_uniformizer_unique", "witnessed_pair_factor",
        "unitInverseSequence", "unitNormSequence", "unitNormSequence_compat",
        "adic_residue_unit", "adic_unit_norm", "adic_primitive_norm_residue",
        "witnessed_norm_factor", "witnessed_adic_norm_iff", "adic_norm_valuation_iff",
        "adic_norm_zero_or_even", "adic_even_weight_realization",
        "adic_companion_weight_even", "adic_norm_weighted_limit_realization",
        "AdicValuationControls.odd_weight_no_norm",
        "AdicValuationControls.nonunit_weight_realization",
    ):
        assert f"'Oracles.PseudocharRep.{name}'" in r.stdout

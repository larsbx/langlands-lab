"""Independent exact controls for saturation and trace-row quotient theorems.

The Python computations use actual finite matrix images and literal integer
contexts. They are adversarial instances, not proofs for infinite groups or
compactness. The general theorems are separately checked in core Lean.
"""
import pytest

from tests.test_pseudochar_completion import (
    I, J, ONE, P, REFLECTION, UNIPOTENT, generated, mul, tr,
)


def row(g, probes):
    return tuple(tr(mul(g, x)) for x in probes)


def saturate(gens, probes):
    """Finite matching of actual successors, retaining representative matrices."""
    reps = [ONE]
    ids = {row(ONE, probes)}
    rounds = []
    for r in reps:
        for g in gens:
            s = mul(g, r)
            witness = row(s, probes)
            if witness not in ids:
                assert all(row(t, probes) != witness for t in reps)
                ids.add(witness)
                reps.append(s)
                rounds.append(len(reps))
    return reps, rounds


@pytest.mark.parametrize("gens", [(I,), (I, J), (I, REFLECTION), (UNIPOTENT,), (I, UNIPOTENT, REFLECTION)])
def test_exact_row_saturation(gens):
    """COMPUTED: bounded_generator_saturation and finite_probes_complete against full images."""
    group = generated(*gens)
    ball = {ONE}
    # Iterate sets of actual values rather than the Lean literal word-list.
    # A closed set gives the image, independently tested below.
    for depth in range(P ** 4):
        next_ball = ball | {mul(g, r) for g in gens for r in ball}
        if next_ball == ball:
            break
        ball = next_ball
    assert ball == set(group)
    probes = tuple(sorted(ball))
    reps, rounds = saturate(gens, probes)
    assert len(reps) <= P ** 4
    assert rounds == list(range(2, len(reps) + 1))
    classes = {row(r, group) for r in group}
    assert {row(r, group) for r in reps} == classes
    assert len(reps) == len(classes)
    for x in group:
        for y in group:
            if row(x, probes) == row(y, probes):
                assert all(row(mul(s, x), group) == row(mul(s, y), group)
                           for s in gens)
                assert all(row(mul(x, s), group) == row(mul(y, s), group)
                           for s in gens)


def test_scalar_trace_is_not_row_control():
    """COMPUTED: a premature one-probe cover of nonsplit C4 loses a real row."""
    group = generated(I)
    inv = mul(mul(I, I), I)
    assert tr(I) == tr(inv)
    assert row(I, [I]) != row(inv, [I])
    bad, _ = saturate((I,), [ONE])
    good, _ = saturate((I,), group)
    assert len(bad) < len(good) == 4


def test_nonsemisimple_matrix_distinctions_are_not_rows():
    """COMPUTED: distinct unipotent matrices collapse into one true trace row."""
    group = generated(UNIPOTENT)
    assert len(group) == 3
    reps, _ = saturate((UNIPOTENT,), group)
    assert reps == [ONE]
    assert len(set(group)) > len({row(g, group) for g in group})


def test_periodic_context_and_local_constancy_controls():
    """COMPUTED: nonsplit integer trace, mod-4 neighborhoods and negative tests."""
    trace = lambda n: (2, 0, 1, 0)[n % 4]
    probes = range(4)
    row_z = lambda x: tuple(trace(x + t) for t in probes)
    assert len({row_z(x) for x in range(-12, 13)}) == 4
    assert trace(1) == trace(-1) and row_z(1) != row_z(-1)
    for x in range(-12, 13):
        for z in range(-12, 13):
            for a in (x - 4, x, x + 4):
                for b in (z - 4, z, z + 4):
                    assert trace(a + b) == trace(x + z)
                    assert row_z(a) == row_z(x)
    # Coarsening to parity would incorrectly identify two trace rows.
    assert 0 % 2 == 2 % 2 and row_z(0) != row_z(2)

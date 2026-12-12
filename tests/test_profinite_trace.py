"""Exact finite quotient controls; the general compactness theorem is Lean's."""
from itertools import product

from tests.test_pseudochar_completion import I, generated, mul, tr


def test_coarsening_cannot_carry_trace():
    """COMPUTED: actual C4→C2 fibers reject premature uniform-level descent."""
    group = generated(I)
    assert len(group) == 4
    fibers = [[group[x] for x in range(4) if x % 2 == y] for y in range(2)]
    assert [set(map(tr, f)) for f in fibers] == [{1, 2}, {0}]
    assert all(group[(a + b) % 4] == mul(group[a], group[b])
               for a, b in product(range(4), repeat=2))
    for i, f in enumerate(fibers):
        assert all(group.index(x) % 2 == i for x in f)
    # A representation on the coarse quotient would have constant trace on
    # each fiber, which the first fiber refutes.
    assert any(len(set(map(tr, f))) > 1 for f in fibers)


def test_common_refinement_recovers_all_cylinder_information():
    """COMPUTED: incomparable finite quotient tests of Z/12Z refine to Z/12Z."""
    source = range(12)
    # Fibers of mod 3 and mod 4; their joint distinctions require mod 12.
    projections = [3, 4, 12]
    assert all((a % 12 == b % 12) ==
               (a % 3 == b % 3 and a % 4 == b % 4)
               for a, b in product(source, repeat=2))
    # Neither coarser quotient refines the other.
    assert any(a % 3 == b % 3 and a % 4 != b % 4 for a, b in product(source, repeat=2))
    assert any(a % 4 == b % 4 and a % 3 != b % 3 for a, b in product(source, repeat=2))
    # Each map is a surjective homomorphism, and the fine level refines both.
    for n in projections:
        assert {x % n for x in source} == set(range(n))
        assert all(((a + b) % 12) % n == (a % n + b % n) % n
                   for a, b in product(source, repeat=2))

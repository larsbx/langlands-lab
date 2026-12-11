"""Exact independent matrix controls for the Lean GL2 completion.

These tests compute actual finite matrix groups, their traces, and the
reconstructed matrices independently in the Python kernel. They do not claim
that the finite instances prove the general reconstruction/descent theorems.
"""
from itertools import product

import pytest

from langlands.gf import GF
from langlands.pseudochar import (
    are_conjugate,
    det,
    determinant_of_pseudocharacter,
    find_all_representations,
    is_homomorphism,
    is_pseudocharacter,
    mat_mul,
    rouquier_entries,
    rouquier_representation,
    trace,
)

P = 3
ONE = (1, 0, 0, 1)
I = (0, 1, 2, 0)  # I² = -1
J = (1, 1, 1, 2)  # J² = -1, JI = -IJ
REFLECTION = (1, 0, 0, 2)
UNIPOTENT = (1, 1, 0, 1)


def mul(x, y):
    return mat_mul(x, y, P)


def generated(*gens):
    """Close a finite group by right multiplication; no table copied from Lean."""
    result = [ONE]
    seen = {ONE}
    for x in result:
        for g in gens:
            y = mul(x, g)
            if y not in seen:
                result.append(y)
                seen.add(y)
    return result


def tr(g):
    return trace(g, P)


def disc(g):
    """Scaled discriminant (T/2)^2 - D, as in Lean."""
    return ((2 * tr(g)) ** 2 - determinant_of_pseudocharacter(tr, mul, P)(g)) % P


@pytest.mark.parametrize(
    "gens,g,wants_pair",
    [((REFLECTION,), REFLECTION, False), ((I, REFLECTION), REFLECTION, True)],
    ids=["split-reducible", "split-irreducible"],
)
def test_split_reconstruction_and_conjugacy(gens, g, wants_pair):
    """COMPUTED: split zero/nonzero pairing branches and finite conjugacy."""
    group = generated(*gens)
    assert is_pseudocharacter(tr, group, mul, ONE, P)
    assert disc(g) == 1
    a, pairing = rouquier_entries(tr, mul, g, 1, 2, P)
    witness = next(((x, y) for x in group for y in group if pairing(x, y)), None)
    assert (witness is not None) == wants_pair
    if witness is None:
        r = lambda x: (a(x), 0, 0, (tr(x) - a(x)) % P)
    else:
        r = rouquier_representation(tr, mul, g, 1, 2, *witness, P)
        assert r is not None
    table = {x: r(x) for x in group}
    assert table[ONE] == ONE and is_homomorphism(table, group, mul, P)
    assert all(trace(table[x], P) == tr(x) for x in group)
    assert are_conjugate(table, {x: x for x in group}, group, P)
    # Both groups have order prime to 3; all their representations are semisimple.
    candidates = find_all_representations(tr, group, mul, ONE, gens, P)
    assert candidates and all(are_conjugate(table, c, group, P) for c in candidates)


@pytest.mark.parametrize("gens,order,wants_pair", [((I,), 4, False), ((I, J), 8, True)],
                         ids=["nonsplit-exchanged-characters", "nonsplit-absolute-irreducible"])
def test_quadratic_reconstruction_and_base_descent(gens, order, wants_pair):
    """COMPUTED: nonsplit C4 and Q8, actual F9 norm and base-field homomorphisms."""
    group = generated(*gens)
    assert len(group) == order and is_pseudocharacter(tr, group, mul, ONE, P)
    assert disc(I) == 2 and all(disc(x) in (0, 2) for x in group)
    field = GF(3, (1, 0, 1))  # theta²=-1=2
    lift = field.from_int
    lam, mu, kap = field.gen, field.neg(field.gen), field.gen
    bar = lambda z: field.pow(z, P)  # independent Frobenius, not the coordinate sign formula
    assert field.mul(kap, field.sub(lam, mu)) == field.one

    def a(x):
        return field.mul(kap, field.sub(lift(tr(mul(I, x))), field.mul(mu, lift(tr(x)))))

    def pairing(x, y):
        terms = field.sub(lift(tr(mul(mul(mul(I, x), I), y))),
                          field.mul(lam, lift(tr(mul(mul(I, x), y)))))
        terms = field.sub(terms, field.mul(mu, lift(tr(mul(mul(x, I), y)))))
        terms = field.add(terms, field.mul(field.mul(mu, lam), lift(tr(mul(x, y)))))
        return field.mul(field.mul(kap, field.neg(kap)), terms)

    assert all(bar(a(x)) == field.sub(lift(tr(x)), a(x)) for x in group)
    assert all(bar(pairing(x, y)) == pairing(y, x) for x in group for y in group)
    any_pair = any(pairing(x, y) != field.zero for x in group for y in group)
    assert any_pair == wants_pair
    anchor = next((x for x in group if pairing(x, x) != field.zero), None)
    assert (anchor is not None) == wants_pair
    if anchor is None:
        off = lambda _: field.zero
    else:
        u = pairing(anchor, anchor)
        assert bar(u) == u
        z = next(z for z in field.elements() if field.mul(z, bar(z)) == u)
        assert z != field.zero
        w = field.inv(z)
        assert field.mul(z, field.inv(u)) == bar(w)
        off = lambda x: field.mul(w, pairing(x, anchor))
    table = {}
    for x in group:
        a0, a1 = a(x)
        b0, b1 = off(x)
        table[x] = ((a0 + b0) % P, 2 * (a1 - b1) % P,
                    (a1 + b1) % P, (a0 - b0) % P)
    assert table[ONE] == ONE and is_homomorphism(table, group, mul, P)
    assert all(trace(table[x], P) == tr(x) and det(table[x], P) != 0 for x in group)
    assert are_conjugate(table, {x: x for x in group}, group, P)
    candidates = find_all_representations(tr, group, mul, ONE, gens, P)
    assert candidates and all(are_conjugate(table, c, group, P) for c in candidates)


def test_repeated_root_and_nonsemisimple_negative_control():
    """COMPUTED: C3 unipotent and scalar traces agree but representations are not conjugate."""
    group = generated(UNIPOTENT)
    assert len(group) == 3 and is_pseudocharacter(tr, group, mul, ONE, P)
    assert all(disc(x) == 0 for x in group)
    chi = lambda x: 2 * tr(x) % P
    assert all(chi(mul(x, y)) == chi(x) * chi(y) % P for x in group for y in group)
    reconstructed = {x: (chi(x), 0, 0, chi(x)) for x in group}
    actual = {x: x for x in group}
    assert is_homomorphism(reconstructed, group, mul, P)
    assert all(trace(reconstructed[x], P) == tr(x) for x in group)
    assert not are_conjugate(reconstructed, actual, group, P)
    candidates = find_all_representations(tr, group, mul, ONE, (UNIPOTENT,), P)
    assert reconstructed in candidates and actual in candidates


@pytest.mark.parametrize("p", [3, 5, 7, 11])
def test_norm_surjectivity_by_independent_frobenius(p):
    """COMPUTED: for every nonsquare in these fields the quadratic norm is onto."""
    squares = {x * x % p for x in range(p)}
    assert len(squares) * 2 > p
    for delta in set(range(p)) - squares:
        field = GF(p, ((-delta) % p, 0, 1))
        norms = {field.pow(x, p + 1) for x in field.elements()}
        assert norms == {field.from_int(x) for x in range(p)}
        assert all(field.pow((x, y), p + 1) == field.from_int(x*x-delta*y*y)
                   for x, y in product(range(p), repeat=2))


def test_three_point_determinant_descent():
    """COMPUTED: independent exhaustive determinant control over F9."""
    field = GF(3, (1, 0, 1))
    count = 0
    for a, b, c, d in product(field.elements(), repeat=4):
        if field.sub(field.mul(a, d), field.mul(b, c)) == field.zero:
            continue
        count += 1
        re = tuple(z[0] for z in (a, b, c, d))
        im = tuple(z[1] for z in (a, b, c, d))
        plus = tuple((x + y) % P for x, y in zip(re, im))
        minus = tuple((x - y) % P for x, y in zip(re, im))
        assert any(det(m, P) for m in (re, plus, minus))
    assert count == (field.order**2 - 1) * (field.order**2 - field.order)

"""Emit an exact SMT-LIB linear program for the periodic private-reset game.

Example: python3 reset_period_lp.py 4 3/4 > reset.smt2
         z3 reset.smt2
"""
import argparse
from fractions import Fraction


def rational(value):
    value = Fraction(value)
    if value < 0:
        return f"(- {rational(-value)})"
    if value.denominator == 1:
        return str(value.numerator)
    return f"(/ {value.numerator} {value.denominator})"


def program(period, discount, ordinary, boundary, letter, test):
    if period < 1 or not 0 < discount < 1 or not 0 < ordinary < boundary <= 1:
        raise ValueError("require H >= 1, 0 < discount < 1, 0 < ordinary < boundary <= 1")
    reset = 1-letter-test
    if min(letter, test, reset) <= 0:
        raise ValueError("letter, test and reset probabilities must be positive")
    # (name, predictive bias, probability that the retained automaton is armed)
    modes = {"boundary": (boundary, boundary), "letter_pre": (0, boundary),
             "blank_post": (0, ordinary), "test_pre": (boundary, ordinary),
             "test_post": (ordinary, ordinary)}
    states = [(0, "boundary")]
    states.extend((k, mode) for k in range(1, period) for mode in modes if mode != "boundary")
    lines = ["(set-logic QF_LRA)"]
    for k in range(period):
        lines.extend([f"(declare-const m_{k} Real)", f"(assert (<= 0 m_{k} 1))"])
    for k, mode in states:
        lines.append(f"(declare-const u_{k}_{mode} Real)")
    for k, mode in states:
        value = f"u_{k}_{mode}"
        match = f"m_{k}"
        strength, carry = modes[mode]
        guess = f"(* {rational(strength)} (- 1 (* 2 {match})))"
        lines.extend([f"(assert (<= {value} {guess}))",
                      f"(assert (<= {value} (- {guess})))"])
        if k+1 == period:
            successor = "u_0_boundary"
        else:
            pre = carry == boundary
            rows = [(test, "test_pre" if pre else "test_post"),
                    (reset, "blank_post"), (letter, "letter_pre" if pre else "blank_post")]
            terms = [f"(* {rational(p)} u_{k+1}_{name})" for p, name in rows]
            successor = "(+ " + " ".join(terms) + ")"
        lines.append(f"(assert (<= {value} (+ (* {rational(1-discount)} (- {match} 1)) "
                     f"(* {rational(discount)} {successor}))))")
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("period", type=int)
    parser.add_argument("discount", type=Fraction)
    for name, default in [("ordinary", "1/4"), ("boundary", "3/4"),
                          ("letter", "1/4"), ("test", "1/4")]:
        parser.add_argument("--"+name, type=Fraction, default=Fraction(default))
    parser.add_argument("--verify-value", type=Fraction,
                        help="check feasibility at this value and infeasibility strictly above it")
    args = parser.parse_args()
    candidate = args.verify_value
    del args.verify_value
    print(program(**vars(args)), end="")
    if candidate is None:
        print("(maximize u_0_boundary)\n(check-sat)\n(get-objectives)")
        print("(get-value (u_0_boundary " + " ".join(f"m_{k}" for k in range(args.period)) + "))")
    else:
        bound = rational(candidate)
        print(f"(push)\n(assert (= u_0_boundary {bound}))\n(check-sat)\n(pop)")
        print(f"(assert (> u_0_boundary {bound}))\n(check-sat)")

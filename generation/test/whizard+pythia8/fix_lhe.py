#!/usr/bin/env python3
"""Rewrite a Whizard e+e- LHE file so that Pythia8 can shower it with unchanged kinematics.

Usage: fix_lhe.py in.lhe out.lhe

Whizard writes the beams as extra status -9 entries, with the ISR photons attached to them;
Pythia8 8.315 crashes on that. Here the event becomes e+ e- -> (everything outgoing, ISR photons
included), with massless collinear incoming e+e- carrying the total E and pz. The total pT is zero,
because the ISR recoil is included. Photons below 1 keV are dropped, as are Whizard's <weights>
(matrix elements, not event weights; events are unweighted).
"""
import sys


def fix(block):
    head = block[0].split()
    parts = [line.split() for line in block[1:1 + int(head[0])]]
    out = [p for p in parts if p[1] == "1" and not (p[0] == "22" and float(p[9]) < 1e-6)]
    energy = sum(float(p[9]) for p in out)
    pz = sum(float(p[8]) for p in out)
    e_minus, e_plus = (energy + pz) / 2, (energy - pz) / 2
    head[0] = str(2 + len(out))
    lines = [" ".join(head),
             f"11 -1 0 0 0 0 0. 0. {e_minus:.10E} {e_minus:.10E} 0. 0. 9.",
             f"-11 -1 0 0 0 0 0. 0. {-e_plus:.10E} {e_plus:.10E} 0. 0. 9."]
    lines += [" ".join(p[:2] + ["1", "2"] + p[4:]) for p in out]
    return "<event>\n " + "\n ".join(lines) + "\n</event>\n"


def main(fin, fout):
    n, block = 0, None
    with open(fin) as f, open(fout, "w") as g:
        for line in f:
            tag = line.strip()
            if tag == "<event>":
                block = []
            elif tag == "</event>":
                g.write(fix(block))
                n, block = n + 1, None
            elif block is not None:
                block.append(line)
            else:
                g.write(line)
    print(f"fix_lhe: {n} events -> {fout}")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(*sys.argv[1:])

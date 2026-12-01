# Generator tests: e+e- -> nu_mu nu_mu~ H(jj) at 240 GeV

Three generator setups, seven channels each (Hbb Hcc Hss Huu Hdd Hgg Htautau). Generator level only, no Delphes.

| directory | hard process, ISR, beam spread | shower, hadronization, decays |
|---|---|---|
| `whizard+pythia6` | Whizard 3.1.5 | Pythia6, OPAL-like tune (inside Whizard) |
| `whizard+pythia8` | Whizard 3.1.5 -> LHE -> `fix_lhe.py` | Pythia 8.315 (k4Gen) |
| `pythia8` | Pythia 8.315 (k4Gen) | Pythia 8.315 |

Common choices: nu_mu only (ZH, no WW fusion), 0.165% beam energy spread, vertex smearing
9.7 um / 25.5 nm / 0.64 mm (values of the Pythia8 cards on FCC-config main), no time smearing,
no decay volume: K0S, Lambda, ... always decay; pi, K+-, K0L, mu, n are stable.

## Running

    ./pythia8/run.sh         <process|all> [nevents=1000] [seed=1000] [outdir]
    ./whizard+pythia6/run.sh <process|all> [nevents=1000] [seed=1000] [outdir]
    ./whizard+pythia8/run.sh <process|all> [nevents=1000] [seed=1000] [outdir]

    # e.g.
    ./whizard+pythia8/run.sh Hbb 1000 1000
    source common/setup.sh && python3 common/validate.py whizard+pythia8/output/*.hepmc

Output: `.hepmc` (HepMC3 ascii, ~20 kB/event), plus `.stdhep` (whizard+pythia6) or `.lhe` (whizard+pythia8).

## Origin of the cards

- `whizard+pythia6`: FCC-config `pre_summer2026` cards + added vertex smearing.
- `whizard+pythia8`: same hard process; one `.sin` for all channels, as the H is decayed by Pythia8.
- `pythia8`: FCC-config `main` branch, `p8_BES_ee_ZH_ecm240.cmd` + forced Z and H decays + long-lived setting.

## Why not Whizard's internal Pythia8 interface?

`$shower_method = "PYTHIA8"` runs, but it removed the beam energy spread (total energy rms 0.001 instead of 0.28 GeV) and was ~3x slower for 500 events.

Passing Whizard's LHE to Pythia8 directly does not work either.
Pythia crashes on the beam entries, and without them it adds its own beam remnants.
Hence `fix_lhe.py`.

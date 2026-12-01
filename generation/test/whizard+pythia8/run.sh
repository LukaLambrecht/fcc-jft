#!/bin/bash

# Run whizard + pythia8 test
# Usage: ./run.sh <process|all> [nevents] [seed] [outdir]

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$HERE/../common/setup.sh" > /dev/null
parse_args "$@"
set -e
for P in $RUN; do
  # initializations
  S=$(proc_seed $P $SEED)
  W=$(mktemp -d)
  cd "$W"
  NAME=wzp8_ee_nunuH_${P}_ecm240
  # 1) hard process with Whizard -> LHE
  { echo "n_events = $NEV"; echo "seed = $S"; cat "$HERE/cards/wz_ee_nunuH_ecm240.sin"; } > card.sin
  whizard card.sin > whizard.log 2>&1 || { tail whizard.log; echo "FAILED $NAME (whizard), see $W"; exit 1; }
  # 2) make the LHE record digestible for Pythia8 (see fix_lhe.py)
  python3 "$HERE/fix_lhe.py" proc.lhe fixed.lhe
  # 3) shower, hadronization, decays with Pythia8 (k4Gen)
  { cat "$HERE/cards/$NAME.cmd"; echo "Beams:LHEF = $W/fixed.lhe"; echo "Random:seed = $S"; } > card.cmd
  CARD=$W/card.cmd NEV=$NEV HEPMC_OUT=$W/out.hepmc k4run "$HERE/../common/run_pythia8.py" > log.txt 2>&1 || { tail log.txt; echo "FAILED $NAME (pythia8), see $W"; exit 1; }
  # copy output
  cp fixed.lhe "$OUT/$NAME.lhe"
  cp out.hepmc "$OUT/$NAME.hepmc"
  cp whizard.log "$OUT/$NAME.whizard.log"
  cp log.txt "$OUT/$NAME.log"
  echo "done: $OUT/$NAME.{lhe,hepmc}"; rm -rf "$W"
done

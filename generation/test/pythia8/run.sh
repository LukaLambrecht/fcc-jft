#!/bin/bash

# Run pure-pythia8 test.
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
  NAME=p8_ee_nunuH_${P}_ecm240
  # add seed to card
  { cat "$HERE/cards/$NAME.cmd"; echo "Random:seed = $S"; } > card.cmd
  # run pythia8
  CARD=$W/card.cmd NEV=$NEV HEPMC_OUT=$W/out.hepmc k4run "$HERE/../common/run_pythia8.py" > log.txt 2>&1 || { tail log.txt; echo "FAILED $NAME, see $W"; exit 1; }
  # copy output
  cp out.hepmc "$OUT/$NAME.hepmc"
  cp log.txt "$OUT/$NAME.log"
  echo "done: $OUT/$NAME.hepmc"; rm -rf "$W"
done

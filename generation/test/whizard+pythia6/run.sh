#!/bin/bash

# Run whizard + pythia6 test.
# Usage: ./run.sh <process | all> [nevents] [seed] [outdir]

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$HERE/../common/setup.sh" > /dev/null
parse_args "$@"
set -e
for P in $RUN; do
  # initializations
  S=$(proc_seed $P $SEED)
  W=$(mktemp -d)
  cd "$W"
  NAME=wzp6_ee_nunuH_${P}_ecm240
  # add n_events and seed to input card
  { echo "n_events = $NEV"; echo "seed = $S"; cat "$HERE/cards/$NAME.sin"; } > card.sin
  # run whizard
  whizard card.sin > log.txt 2>&1 || { tail log.txt; echo "FAILED $NAME, see $W"; exit 1; }
  # copy output
  cp proc.stdhep "$OUT/$NAME.stdhep"
  cp proc.hepmc "$OUT/$NAME.hepmc"
  cp log.txt "$OUT/$NAME.log"
  echo "done: $OUT/$NAME.{stdhep,hepmc}"
  # remove working directory
  rm -rf "$W"
done

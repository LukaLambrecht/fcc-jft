# Common setup script for sample generation tests.
# Usage: source this.
# Note: uses pinned releases (Whizard 3.1.5, Pythia 8.315, k4Gen 0.1pre15).

# source key4hep
source /cvmfs/sw.hsf.org/key4hep/setup.sh -r 2026-04-08
export OMP_NUM_THREADS=1   # Whizard otherwise uses all cores of the node

# define processes
PROCESSES="Hbb Hcc Hss Huu Hdd Hgg Htautau"

# set random seed (different per process: base seed + position in PROCESSES)
proc_seed() { local i=0 p; for p in $PROCESSES; do [ "$p" = "$1" ] && echo $(( $2 + i )); i=$((i+1)); done; }

# parse arguments passed to specific run.sh scripts.
# note: usage of all run.sh scripts:
#       run.sh <process|all> [nevents=1000] [seed=1000] [outdir=<here>/output]
parse_args() {
  if [ $# -lt 1 ]; then echo "usage: $0 <process|all> [nevents=1000] [seed=1000] [outdir=output]"; echo "processes: $PROCESSES"; exit 1; fi
  RUN=$1; [ "$RUN" = all ] && RUN=$PROCESSES
  NEV=${2:-1000}; SEED=${3:-1000}; OUT=${4:-$HERE/output}; mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd)
  for P in $RUN; do [[ " $PROCESSES " == *" $P "* ]] || { echo "unknown process $P"; exit 1; }; done
}

# fcc-jft utilities

## characterize_samples.py

Summarizes a directory of ROOT sample chunks named `<process>_<chunk>.root`
(e.g. `stage2_Hbb_12.root` -> process `stage2_Hbb`, chunk 12).

It prints tables of:
- files / chunks per process (chunk range and missing chunks),
- entries per file,
- entries per process (total, mean, std, min, max),
- optionally (`--branches`), the branch names and types, with a check that all files share them.

### Usage

```bash
python3 characterize_samples.py /eos/experiment/fcc/ee/jet_flavour_tagging/pre_summer2026/samples_v1/chunks [--branches] [--no-per-file] [-t TREE] [-j 8] [--fmt TABLEFMT]
```

- Inputs can be one or more directories (top level only, not recursive) and/or `.root` files.
- `-t/--tree`: TTree name (default: the first TTree in each file).
- `--no-per-file`: skip the per-file entries table.
- `-j/--workers`: number of files read in parallel (default 8).
- `--fmt`: any `tabulate` table format (default `simple_outline`).

## generation/test

Test different generator setups for autumn2026 campaign sample requests.

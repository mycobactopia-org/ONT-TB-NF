# Tool versions

Pinned per-process (per-tool biocontainers, verified against the live quay.io/biocontainers
API — not guessed), matching the exact versions in upstream HKU-BAL/ONT-TB-NF's
`conda create -n ont_tb samtools=1.15.1 minimap2=2.24 nanoplot=1.40.2 mosdepth=0.3.3
flye=2.9.1 nanofilt fastqc bedtools -c bioconda` recipe (README), plus the two tools that
recipe omits despite the code requiring them (pysam, bcftools).

| Tool | Version | Container |
|---|---|---|
| FastQC | 0.12.1 | `quay.io/biocontainers/fastqc:0.12.1--hdfd78af_0` |
| NanoFilt | 2.8.0 | `quay.io/biocontainers/nanofilt:2.8.0--py_0` |
| minimap2 | 2.24 | `quay.io/biocontainers/minimap2:2.24--h7132678_1` |
| samtools | 1.15.1 | `quay.io/biocontainers/samtools:1.15.1--h6899075_1` |
| pysam | 0.19.1 | `quay.io/biocontainers/pysam:0.19.1--py310hff46b53_1` |
| mosdepth | 0.3.3 | `quay.io/biocontainers/mosdepth:0.3.3--h37c5b7d_2` |
| Clair3 | v0.1-r12 (model `r941_prom_sup_g5014`, baked into image) | `hkubal/clair3:v0.1-r12` (upstream-pinned, unchanged) |
| TBProfiler | 4.3.0 | `quay.io/biocontainers/tb-profiler:4.3.0--pypyh5e36f6f_0` (upstream-pinned, unchanged) |
| bcftools | 1.15.1 | `quay.io/biocontainers/bcftools:1.15.1--h0ea216a_0` |
| bedtools | 2.31.0 | `quay.io/biocontainers/bedtools:2.31.0--hf5e1c6e_3` |

**NanoPlot** (in the README's conda env) and **Guppy**/**MegaPath-Nano** (external
binaries) are not vendored — see "Excluded from this port" below.

To bump any pin: change the one container tag on the corresponding module + re-run parity
(standalone vs. the raw upstream `run_tb.nf`/`run_tb_amplicon.nf` scripts still living on
`main`).

## Per-tool container decomposition

Upstream runs everything in one shared conda env / two containers (Clair3, TBProfiler).
Per user decision, this port instead pins one official biocontainer per tool — no image
we build or maintain. Two consequences:

- **`run_aln`** (`minimap2 | samtools sort | samtools view`) is split into
  `MINIMAP2_ALIGN` (writes SAM) → `SAMTOOLS_SORT_FILTER` (sort/filter/index). Same two
  commands, now with a SAM file as the hand-off instead of a shell pipe — no change to
  either tool's arguments or output.
- **Amplicon consensus building** (`bcftools view | bedtools intersect | bcftools view -Oz
  | tabix | awk + samtools faidx | bcftools consensus`) is split into five atomic
  processes: `BCFTOOLS_VIEW_PASS` → `BEDTOOLS_INTERSECT` → `BCFTOOLS_COMPRESS_TABIX`,
  and (run once, since it depends only on the shared reference+BED, not per-sample data)
  `SAMTOOLS_FAIDX_REGION` → `BCFTOOLS_CONSENSUS`. `BCFTOOLS_CONSENSUS` uses `-f
  region.fa` explicitly where upstream piped the reference into `bcftools consensus` via
  stdin — same reference, same VCF, same resulting FASTA, just an explicit flag instead
  of a pipe.

## Upstream bugs fixed during the port (facilitation only, not vendored pipeline logic)

1. **Amplicon default BED path mismatch**: `run_tb_amplicon.nf`'s default
   `--amplicon_bed` points at a nonexistent `data/amplicon.bed`; the actual shipped file
   is `data/Amplicon_on_H37RV.bed`. Fixed: `ontnf_amplicon_bed` now defaults to the real
   file.
2. **Missing pysam/bcftools in the documented conda env**: both are hard requirements
   (`filter_bam_by_AS_ratio.py` needs pysam; the amplicon consensus step needs bcftools)
   but absent from the README's `conda create` line. Fixed: both now have their own
   pinned containers (see table above).
3. **Dead code**: `run_tb.nf` defines a Flye-based `run_get_consensus` process that is
   never called in its `workflow {}` block. Dropped — no functional impact (confirmed
   unreachable in upstream).
4. **`minimap2 -I` argument not interpolated**: `run_aln` calls
   `minimap2 ... -I params.alignment_work_space ...` — missing the `$` before `params`,
   so minimap2 receives the literal string `"params.alignment_work_space"` instead of
   `"20G"`. Numerically harmless for M. tuberculosis's ~4.4 Mb genome (minimap2's index
   chunking only matters for much larger references, so this never engages), but fixed
   properly (`-I ${alignment_work_space}`) since it's clearly unintended.
5. **`os.system('samtools index ...')` inside `filter_bam_by_AS_ratio.py`**: shells out
   to a `samtools` binary that the per-tool `pysam`-only container doesn't have. Replaced
   with `pysam.index(output_name)` — the same underlying htslib call `samtools index`
   itself makes, producing an identical `.bai`, with no second tool/container needed.

## Excluded from this port

- **Guppy basecalling** (`run_Basecalling`, `--fast5_dir`/`--guppy_*` params): Guppy is
  proprietary Oxford Nanopore software, not containerizable/vendorable. `--mode ont`
  accepts pre-basecalled FASTQ only, matching mtbseq/magma/clockwork's FASTQ-in
  convention in tbanalyzer.
- **MegaPath-Nano** (`run_Megapath`, `--megapath_path`): fully external, optional,
  off-by-default taxonomic classification step, unrelated to the TB variant-calling/
  resistance-prediction path this integration targets.

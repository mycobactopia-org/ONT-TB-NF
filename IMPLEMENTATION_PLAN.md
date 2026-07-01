# ONT-TB-NF DSL2 port — implementation plan

Standalone DSL2 modularization of `HKU-BAL/ONT-TB-NF` (WGS/adaptive-sequencing +
amplicon Nanopore TB analysis), on the way to `nf-core/tbanalyzer --mode ont`. Same
three-phase shape used for the clockwork integration.

## Phase A — standalone DSL2 port + parity (this branch, `dsl2-tbanalyzer`)
- [x] Modularize `run_tb.nf` + `run_tb_amplicon.nf` into per-process modules under
      `modules/local/`, each pinned to a verified per-tool biocontainer (see
      `docs/TOOL_VERSIONS.md`).
- [x] Unify both entrypoints into a single `ONT_TB_NF` workflow, branching on
      `ontnf_input_type` ('wgs'|'amplicon') only where upstream's two scripts actually
      diverge (Clair3 `--bed_fn`, coverage-summary column, consensus+TBProfiler input).
- [x] Port to an nf-schema samplesheet (`sample,fastq_long` — single long-read FASTQ,
      multi-sample capable, unlike upstream's single-sample CLI flags).
- [x] Fix the 5 upstream bugs/gaps found during the port (documented in
      `docs/TOOL_VERSIONS.md`): amplicon BED default path, missing pysam/bcftools pins,
      dead Flye consensus code, unintended `minimap2 -I` literal string, and
      `filter_bam_by_AS_ratio.py`'s `os.system('samtools index ...')` call (no samtools
      binary in the pysam-only container) replaced with `pysam.index()`.
- [ ] Source a real ENA/SRA Nanopore M. tuberculosis test dataset (WGS and, if available,
      amplicon), subsample, stage into `assets/samplesheet_test{,_amplicon}.csv` and the
      Zenodo test-data family (currently placeholder headers only — blocked on dataset
      discovery, tracked as a separate task).
- [ ] Validate parity: this port's output == raw upstream `run_tb.nf`/`run_tb_amplicon.nf`
      (still on `main`, unmodified) on the same sample/ref/containers. Diff Clair3 VCF
      (`bcftools norm`) + TBProfiler CSV report.

## Phase B — vendor into tbanalyzer (branch `integrate-ont` off dev)
- [ ] `modules/local/ontnf/*` (version-isolated, own container pins, not shared with
      other modes).
- [ ] `workflows/ontnf.nf` (entry workflow `ONTNF`, take samplesheet, emit vcf +
      tbprofiler_report + multiqc_report(empty) + versions).
- [ ] `conf/ontnf_base.config` (`ontnf_*` params, loaded unconditionally like
      magma/clockwork) + `conf/ontnf_test.config` + `test_ont` profile.
- [ ] `assets/schema_input.json` — extend `anyOf` with `{required: [sample, fastq_long]}`.
- [ ] `nextflow_schema.json` — `ontnf_options` group, mode enum `+ont`.
- [ ] `main.nf` — `else if (params.mode == "ont")` dispatch.
- [ ] Stub-run verify.

## Phase C — cluster parity validation (`ABC_CLI_CONTEXT`-scoped)
- [ ] Real Docker/cluster run: standalone vs. integrated vs. baseline (raw upstream
      scripts), both input types if test data allows.
- [ ] Acceptance: integrated == standalone == baseline (Clair3 VCF + TBProfiler report).

## Status (2026-07-01)
Phase A structural groundwork complete (all modules + unified workflow written, config
parses). Blocked on: (1) sourcing real ONT test data, (2) a Docker/cluster environment to
actually execute and diff against baseline. Both are Phase A completion items before
Phase B vendoring begins.

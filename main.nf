#!/usr/bin/env nextflow
/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    ONT-TB-NF (DSL2 port)
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    Standalone DSL2 modularization of HKU-BAL/ONT-TB-NF's run_tb.nf + run_tb_amplicon.nf
    (WGS/adaptive-sequencing and amplicon Nanopore TB analysis), unified behind a single
    ontnf_input_type param. Built for parity validation vs the two baseline upstream
    scripts and for inclusion in nf-core/tbanalyzer as --mode ont.
----------------------------------------------------------------------------------------
*/

nextflow.enable.dsl = 2

include { samplesheetToList } from 'plugin/nf-schema'
include { ONT_TB_NF         } from './workflows/ont_tb_nf'

workflow {

    main:

    // Input: sample,fastq_long samplesheet (single Nanopore long-read FASTQ per sample;
    // pre-basecalled only — upstream's optional Guppy basecalling-from-FAST5 path is not vendored)
    ch_reads = Channel
        .fromList(samplesheetToList(params.input, "${projectDir}/assets/schema_input.json"))
        .map { meta, fastq_long -> [ meta, fastq_long ] }

    ONT_TB_NF(
        ch_reads
    )
}

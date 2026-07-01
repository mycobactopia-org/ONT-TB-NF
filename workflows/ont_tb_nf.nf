include { FASTQC                } from '../modules/local/fastqc/main'
include { NANOFILT              } from '../modules/local/nanofilt/main'
include { MINIMAP2_ALIGN        } from '../modules/local/minimap2_align/main'
include { SAMTOOLS_SORT_FILTER  } from '../modules/local/samtools_sort_filter/main'
include { FILTER_BAM_AS_RATIO   } from '../modules/local/filter_bam_as_ratio/main'
include { MOSDEPTH              } from '../modules/local/mosdepth/main'
include { SAMTOOLS_FLAGSTAT     } from '../modules/local/samtools_flagstat/main'
include { COVERAGE_SUMMARY      } from '../modules/local/coverage_summary/main'
include { VARIANT_CALL_CLAIR3   } from '../modules/local/variant_call_clair3/main'
include { TBPROFILER_BAM        } from '../modules/local/tbprofiler_bam/main'
include { TBPROFILER_FASTA      } from '../modules/local/tbprofiler_fasta/main'
include { BCFTOOLS_VIEW_PASS    } from '../modules/local/bcftools_view_pass/main'
include { BEDTOOLS_INTERSECT    } from '../modules/local/bedtools_intersect/main'
include { BCFTOOLS_COMPRESS_TABIX } from '../modules/local/bcftools_compress_tabix/main'
include { SAMTOOLS_FAIDX_REGION } from '../modules/local/samtools_faidx_region/main'
include { BCFTOOLS_CONSENSUS    } from '../modules/local/bcftools_consensus/main'

// ontnf_input_type is a single, pipeline-wide setting ('wgs' or 'amplicon'), matching upstream's
// two separate entrypoints (run_tb.nf / run_tb_amplicon.nf) — never mixed per-sample within one run.
workflow ONT_TB_NF {

    take:
    ch_samplesheet // channel: [ meta, fastq_long ]

    main:
    ch_versions = Channel.empty()

    input_type   = params.ontnf_input_type
    ref          = file(params.ontnf_ref,          checkIfExists: true)
    ref_fai      = file(params.ontnf_ref_fai,       checkIfExists: true)
    gene_bed     = file(params.ontnf_gene_bed,      checkIfExists: true)
    amplicon_bed = file(params.ontnf_amplicon_bed,  checkIfExists: true)
    no_file      = file("${projectDir}/assets/NO_FILE")

    ch_reads = ch_samplesheet.map { meta, fastq -> [ meta + [input_type: input_type], fastq ] }

    FASTQC(ch_reads)
    ch_versions = ch_versions.mix(FASTQC.out.versions)

    NANOFILT(ch_reads, params.ontnf_nanofilt_options)
    ch_versions = ch_versions.mix(NANOFILT.out.versions)

    MINIMAP2_ALIGN(NANOFILT.out.reads, ref, params.ontnf_alignment_work_space)
    ch_versions = ch_versions.mix(MINIMAP2_ALIGN.out.versions)

    SAMTOOLS_SORT_FILTER(MINIMAP2_ALIGN.out.sam)
    ch_versions = ch_versions.mix(SAMTOOLS_SORT_FILTER.out.versions)

    FILTER_BAM_AS_RATIO(SAMTOOLS_SORT_FILTER.out.bam)
    ch_versions = ch_versions.mix(FILTER_BAM_AS_RATIO.out.versions)

    ch_bam = FILTER_BAM_AS_RATIO.out.bam

    coverage_bed = input_type == 'wgs' ? gene_bed : amplicon_bed
    MOSDEPTH(ch_bam, coverage_bed)
    ch_versions = ch_versions.mix(MOSDEPTH.out.versions)

    SAMTOOLS_FLAGSTAT(ch_bam)
    ch_versions = ch_versions.mix(SAMTOOLS_FLAGSTAT.out.versions)

    coverage_col = input_type == 'wgs' ? 5 : 4
    ch_coverage_in = MOSDEPTH.out.regions
        .join(SAMTOOLS_FLAGSTAT.out.stats)
        .join(ch_bam)
    COVERAGE_SUMMARY(ch_coverage_in, coverage_col)

    clair3_bed = input_type == 'amplicon' ? amplicon_bed : no_file
    VARIANT_CALL_CLAIR3(ch_bam, ref, ref_fai, clair3_bed, params.ontnf_c3_model)
    ch_versions = ch_versions.mix(VARIANT_CALL_CLAIR3.out.versions)

    ch_tbprofiler_report = Channel.empty()

    if (input_type == 'wgs') {
        TBPROFILER_BAM(ch_bam)
        ch_versions = ch_versions.mix(TBPROFILER_BAM.out.versions)
        ch_tbprofiler_report = TBPROFILER_BAM.out.results
    }
    else {
        ch_vcf_tbi = VARIANT_CALL_CLAIR3.out.vcf.join(VARIANT_CALL_CLAIR3.out.tbi)
        BCFTOOLS_VIEW_PASS(ch_vcf_tbi)
        BEDTOOLS_INTERSECT(BCFTOOLS_VIEW_PASS.out.vcf, amplicon_bed)
        BCFTOOLS_COMPRESS_TABIX(BEDTOOLS_INTERSECT.out.vcf)
        SAMTOOLS_FAIDX_REGION(ref, ref_fai, amplicon_bed)
        // SAMTOOLS_FAIDX_REGION runs once (ref+bed only, no per-sample input) but
        // BCFTOOLS_CONSENSUS runs per sample — .first() broadcasts the single emission
        // as a reusable value channel instead of being exhausted after sample 1.
        BCFTOOLS_CONSENSUS(BCFTOOLS_COMPRESS_TABIX.out.vcf, SAMTOOLS_FAIDX_REGION.out.fasta.first())
        TBPROFILER_FASTA(BCFTOOLS_CONSENSUS.out.fasta)
        ch_versions = ch_versions.mix(TBPROFILER_FASTA.out.versions)
        ch_tbprofiler_report = TBPROFILER_FASTA.out.results
    }

    emit:
    vcf                = VARIANT_CALL_CLAIR3.out.vcf
    tbprofiler_report   = ch_tbprofiler_report
    versions            = ch_versions
}

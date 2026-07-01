// Region extraction depends only on the (shared) reference + amplicon BED, not per-sample data,
// so this runs once and its output is reused across all samples in the workflow.
process SAMTOOLS_FAIDX_REGION {
    label 'process_single'
    container 'quay.io/biocontainers/samtools:1.15.1--h6899075_1'

    input:
    path ref
    path ref_fai
    path amplicon_bed

    output:
    path "region.fa", emit: fasta

    script:
    """
    awk '{split(\$0,a," "); printf "%s:%s-%s\\n", a[1],a[2],a[3] }' ${amplicon_bed} > amplicon.region
    samtools faidx ${ref} -r amplicon.region > region.fa
    """

    stub:
    """
    touch region.fa
    """
}

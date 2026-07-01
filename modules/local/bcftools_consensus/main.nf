process BCFTOOLS_CONSENSUS {
    tag "${meta.id}"
    label 'process_single'
    container 'quay.io/biocontainers/bcftools:1.15.1--h0ea216a_0'

    input:
    tuple val(meta), path(vcf), path(tbi)
    path region_fa

    output:
    tuple val(meta), path("target.fa"), emit: fasta

    script:
    """
    bcftools consensus -f ${region_fa} ${vcf} > target.fa
    """

    stub:
    """
    touch target.fa
    """
}

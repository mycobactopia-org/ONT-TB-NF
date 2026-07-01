process BCFTOOLS_COMPRESS_TABIX {
    tag "${meta.id}"
    label 'process_single'
    container 'quay.io/biocontainers/bcftools:1.15.1--h0ea216a_0'

    input:
    tuple val(meta), path(vcf)

    output:
    tuple val(meta), path("tar.vcf.gz"), path("tar.vcf.gz.tbi"), emit: vcf

    script:
    """
    bcftools view ${vcf} -O z -o tar.vcf.gz
    tabix tar.vcf.gz
    """

    stub:
    """
    touch tar.vcf.gz tar.vcf.gz.tbi
    """
}

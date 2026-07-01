process BCFTOOLS_VIEW_PASS {
    tag "${meta.id}"
    label 'process_single'
    container 'quay.io/biocontainers/bcftools:1.15.1--h0ea216a_0'

    input:
    tuple val(meta), path(vcf), path(tbi)

    output:
    tuple val(meta), path("tmp.vcf"), emit: vcf

    script:
    """
    bcftools view -f 'PASS,.' ${vcf} > tmp.vcf
    """

    stub:
    """
    touch tmp.vcf
    """
}

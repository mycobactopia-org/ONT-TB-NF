process BEDTOOLS_INTERSECT {
    tag "${meta.id}"
    label 'process_single'
    container 'quay.io/biocontainers/bedtools:2.31.0--hf5e1c6e_3'

    input:
    tuple val(meta), path(vcf)
    path amplicon_bed

    output:
    tuple val(meta), path("tmp1.vcf"), emit: vcf

    script:
    """
    bedtools intersect -a ${vcf} -b ${amplicon_bed} -header > tmp1.vcf
    """

    stub:
    """
    touch tmp1.vcf
    """
}

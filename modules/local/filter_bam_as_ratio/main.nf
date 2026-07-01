process FILTER_BAM_AS_RATIO {
    tag "${meta.id}"
    label 'process_low'
    container 'quay.io/biocontainers/pysam:0.19.1--py310hff46b53_1'

    input:
    tuple val(meta), path(bam), path(bai)

    output:
    tuple val(meta), path("${meta.id}.bam"), path("${meta.id}.bam.bai"), emit: bam
    path "versions.yml",                                                emit: versions

    script:
    """
    filter_bam_by_AS_ratio.py ${bam} 1.2 0 ${meta.id}.bam

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        pysam: \$(python3 -c "import pysam; print(pysam.__version__)")
    END_VERSIONS
    """

    stub:
    """
    touch ${meta.id}.bam ${meta.id}.bam.bai versions.yml
    """
}

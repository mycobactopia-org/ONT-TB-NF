process SAMTOOLS_FLAGSTAT {
    tag "${meta.id}"
    label 'process_low'
    container 'quay.io/biocontainers/samtools:1.15.1--h6899075_1'

    input:
    tuple val(meta), path(bam), path(bai)

    output:
    tuple val(meta), path("mapping.stats"), emit: stats
    path "versions.yml",                    emit: versions

    script:
    """
    samtools flagstat ${bam} > mapping.stats

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        samtools: \$(samtools --version | head -n1 | sed 's/samtools //')
    END_VERSIONS
    """

    stub:
    """
    touch mapping.stats versions.yml
    """
}

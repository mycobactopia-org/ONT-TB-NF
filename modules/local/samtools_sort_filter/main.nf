process SAMTOOLS_SORT_FILTER {
    tag "${meta.id}"
    label 'process_medium'
    container 'quay.io/biocontainers/samtools:1.15.1--h6899075_1'

    input:
    tuple val(meta), path(sam)

    output:
    tuple val(meta), path("${meta.id}_ori.bam"), path("${meta.id}_ori.bam.bai"), emit: bam
    path "versions.yml",                                                        emit: versions

    script:
    """
    samtools sort -@ ${task.cpus} ${sam} | samtools view -F 2048 -b > ${meta.id}_ori.bam
    samtools index ${meta.id}_ori.bam

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        samtools: \$(samtools --version | head -n1 | sed 's/samtools //')
    END_VERSIONS
    """

    stub:
    """
    touch ${meta.id}_ori.bam ${meta.id}_ori.bam.bai versions.yml
    """
}

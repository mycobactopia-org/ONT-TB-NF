process MINIMAP2_ALIGN {
    tag "${meta.id}"
    label 'process_medium'
    container 'quay.io/biocontainers/minimap2:2.24--h7132678_1'

    input:
    tuple val(meta), path(reads)
    path ref
    val alignment_work_space

    output:
    tuple val(meta), path("*.sam"), emit: sam
    path "versions.yml",            emit: versions

    script:
    """
    minimap2 -ax map-ont -t ${task.cpus} -I ${alignment_work_space} ${ref} ${reads} > ${meta.id}.sam

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        minimap2: \$(minimap2 --version)
    END_VERSIONS
    """

    stub:
    """
    touch ${meta.id}.sam versions.yml
    """
}

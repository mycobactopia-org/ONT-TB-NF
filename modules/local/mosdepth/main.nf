process MOSDEPTH {
    tag "${meta.id}"
    label 'process_low'
    container 'quay.io/biocontainers/mosdepth:0.3.3--h37c5b7d_2'

    input:
    tuple val(meta), path(bam), path(bai)
    path bed

    output:
    tuple val(meta), path("*.summary.txt"),      emit: summary
    tuple val(meta), path("${meta.id}.regions.bed.gz"), emit: regions
    path "versions.yml",                         emit: versions

    script:
    """
    mosdepth -F 3844 -t ${task.cpus} -b ${bed} "${meta.id}" "${bam}"

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        mosdepth: \$(mosdepth --version | sed 's/mosdepth //')
    END_VERSIONS
    """

    stub:
    """
    touch ${meta.id}.mosdepth.summary.txt ${meta.id}.regions.bed.gz versions.yml
    """
}

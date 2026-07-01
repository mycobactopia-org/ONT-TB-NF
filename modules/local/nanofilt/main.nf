process NANOFILT {
    tag "${meta.id}"
    label 'process_low'
    container 'quay.io/biocontainers/nanofilt:2.8.0--py_0'

    input:
    tuple val(meta), path(reads)
    val nanofilt_options

    output:
    tuple val(meta), path("out.fq"), emit: reads
    path "versions.yml",             emit: versions

    script:
    """
    if [[ "${nanofilt_options}" != "" ]]; then
        NanoFilt ${nanofilt_options} ${reads} > out.fq
    else
        ln -s ${reads} out.fq
    fi

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        nanofilt: \$(NanoFilt --version 2>&1 | sed 's/NanoFilt //')
    END_VERSIONS
    """

    stub:
    """
    touch out.fq versions.yml
    """
}

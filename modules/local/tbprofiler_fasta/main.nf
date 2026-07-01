process TBPROFILER_FASTA {
    tag "${meta.id}"
    label 'process_medium'
    container 'quay.io/biocontainers/tb-profiler:4.3.0--pypyh5e36f6f_0'
    containerOptions "--cpus=${task.cpus}"

    input:
    tuple val(meta), path(fasta)

    output:
    tuple val(meta), path("results"), emit: results
    path "versions.yml",              emit: versions

    script:
    """
    tb-profiler profile \\
        --fasta ${fasta} \\
        --platform nanopore \\
        --csv \\
        --pdf \\
        --threads ${task.cpus} \\
        --prefix ${meta.id} > log

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        tbprofiler: \$(tb-profiler --version 2>&1 | sed 's/TBProfiler version //')
    END_VERSIONS
    """

    stub:
    """
    mkdir -p results
    touch versions.yml
    """
}

process TBPROFILER_BAM {
    tag "${meta.id}"
    label 'process_medium'
    container 'quay.io/biocontainers/tb-profiler:4.3.0--pypyh5e36f6f_0'
    containerOptions "--cpus=${task.cpus}"

    input:
    tuple val(meta), path(bam), path(bai)

    output:
    tuple val(meta), path("results"), emit: results
    path "versions.yml",              emit: versions

    script:
    """
    mkdir results
    if [ \$(samtools view ${bam} | head -n1 | wc -l | awk '{print \$1}') -ge "1" ]; then
        tb-profiler profile \\
            --bam ${bam} \\
            --platform nanopore \\
            --csv \\
            --pdf \\
            --threads ${task.cpus} \\
            --prefix ${meta.id} > log
    fi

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

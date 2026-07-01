process VARIANT_CALL_CLAIR3 {
    tag "${meta.id}"
    label 'process_high'
    container 'hkubal/clair3:v0.1-r12'
    containerOptions "--cpus=${task.cpus}"

    input:
    tuple val(meta), path(bam), path(bai)
    path ref
    path ref_fai
    path bed
    val c3_model

    output:
    tuple val(meta), path("clair3_out"),                             emit: clair3_dir
    tuple val(meta), path("clair3_out/merge_output.vcf.gz"),         emit: vcf
    tuple val(meta), path("clair3_out/merge_output.vcf.gz.tbi"),     emit: tbi
    path "versions.yml",                                             emit: versions

    script:
    def bed_arg = bed.name != 'NO_FILE' ? "--bed_fn=${bed}" : ''
    """
    /opt/bin/run_clair3.sh \\
        --bam=${bam} \\
        --ref_fn=${ref} \\
        ${bed_arg} \\
        --threads=${task.cpus} \\
        --chunk_size=100000 \\
        --platform="ont" \\
        --sample_name=${meta.id} \\
        --model_path="/opt/models/${c3_model}" \\
        --output=clair3_out \\
        --include_all_ctgs \\
        --no_phasing_for_fa \\
        --haploid_precise > log

    tabix -fp vcf clair3_out/merge_output.vcf.gz

    cat <<-END_VERSIONS > versions.yml
    "${task.process}":
        clair3: \$(/opt/bin/run_clair3.sh --version 2>&1 | tail -n1)
    END_VERSIONS
    """

    stub:
    """
    mkdir -p clair3_out
    touch clair3_out/merge_output.vcf.gz clair3_out/merge_output.vcf.gz.tbi versions.yml
    """
}

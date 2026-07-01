// Faithful port of the summary-printing tail of upstream's run_check_gene_coverage.
// coverage_col is 5 for the WGS gene_bed (named BED -> mosdepth emits chrom,start,end,name,coverage)
// and 4 for the amplicon_bed (unnamed BED -> mosdepth emits chrom,start,end,coverage). This mirrors
// the two upstream scripts' hardcoded $5 vs $4 exactly, driven by the BED shape rather than duplicated code.
process COVERAGE_SUMMARY {
    tag "${meta.id}"
    label 'process_single'
    container 'quay.io/biocontainers/samtools:1.15.1--h6899075_1'

    input:
    tuple val(meta), path(regions_bed_gz), path(mapping_stats), path(bam), path(bai)
    val coverage_col

    output:
    tuple val(meta), path("coverage_summary.txt"), emit: summary
    tuple val(meta), path("read_cnt"),              emit: read_cnt

    script:
    """
    {
      echo "number of TB read found:"
      head -n 1 ${mapping_stats}
      zcat ${regions_bed_gz} | awk -v col=${coverage_col} '{ sum += \$col; n++ } END { if (n > 0) print "average coverage: " sum / n; }'
    } > coverage_summary.txt

    samtools view ${bam} | head -n 1 | wc -l > read_cnt
    """

    stub:
    """
    touch coverage_summary.txt read_cnt
    """
}

# Module 9 practice data

These seven small tables are the input data for Module 9, **shared by the R and Python tracks**. Every one was made from the course `Training/` data (or from public NCBI records) with tools taught in earlier modules. You do **not** need to remake them. Download them as shown in Lesson 1 of your track (for example, [R track Lesson 1](../R_Track/Lesson_1_Getting_Started_R_Track.md), Worked Example 4).

[`make_data.sh`](make_data.sh) contains the exact commands used to make them, so every number in the lessons can be traced back to the raw reads.

| File | Header? | Rows | One row per | Made with |
|------|---------|------|-------------|-----------|
| `read_stats.tsv` | yes | 12 | FASTQ file in `Training/` | `awk` over every FASTQ file |
| `sample_metadata.csv` | yes | 7 | 16S amplicon sample | The `Case` and `Healthy` labels in the file names |
| `long_read_lengths.tsv` | yes | 20,733 | Nanopore read | `awk` over the three long-read files |
| `ebola_depth.tsv` | **no** | 18,959 | Position in the Ebola genome | `bwa mem`, then `samtools depth -a` |
| `ebola_variants.tsv` | **no** | 559 | SNP | `bcftools mpileup`, `bcftools call --ploidy 1 -mv`, then `bcftools query` |
| `ebola_genes.tsv` | yes | 7 | Ebola virus gene | Coding regions from the GenBank record of `AF086833.2` |
| `acmv_blast.tsv` | **no** | 81 | BLAST hit | `blastn -outfmt 6 -evalue 1e-10` |

## Columns

**`read_stats.tsv`**: `file`, `read_type` (`illumina_paired`, `illumina_single`, `nanopore`), `num_reads`, `total_bases`, `min_len`, `mean_len`, `max_len`, `mean_quality` (mean Phred score over all bases), `gc_percent`.

**`sample_metadata.csv`**: `sample_id`, `condition` (`Case` or `Healthy`), `read_file`.

**`long_read_lengths.tsv`**: `sample` (`barcode57`, `barcode58`, `sample3`), `read_length`, `mean_quality` (mean Phred score of the bases in that read).

**`ebola_depth.tsv`**: chromosome, position, depth. This is the standard `samtools depth` layout.

**`ebola_variants.tsv`**: chromosome, position, reference base, alternative base, QUAL, depth (`INFO/DP`). This is the output of `bcftools query -f '%CHROM\t%POS\t%REF\t%ALT\t%QUAL\t%INFO/DP\n'`.

**`ebola_genes.tsv`**: `gene`, `start`, `end`, `product`. The coordinates are the coding sequence (CDS) of each gene, not the whole transcribed gene. The seven regions do not overlap, so each genome position belongs to at most one gene.

**`acmv_blast.tsv`**: the 12 standard BLAST tabular columns: `qseqid`, `sseqid`, `pident`, `length`, `mismatch`, `gapopen`, `qstart`, `qend`, `sstart`, `send`, `evalue`, `bitscore`.

## Sources

- **Ebola virus**: reads from SRR1553607 (Sierra Leone, 2014) in `Training/short_reads/paired/`, mapped to the Ebola virus Mayinga 1976 reference genome [`AF086833.2`](https://www.ncbi.nlm.nih.gov/nuccore/AF086833.2). Only about 1.4% of the reads map. The rest are mostly host reads.
- **16S amplicons**: the seven `SRR112824xx` files in `Training/short_reads/unpaired/`. These are merged read pairs, so their quality scores are higher than normal Illumina reads.
- **Cassava Nanopore reads**: `barcode57`, `barcode58`, and `sample3` in `Training/long_reads/`, searched against African cassava mosaic virus DNA-A [`NC_001467.1`](https://www.ncbi.nlm.nih.gov/nuccore/NC_001467.1) and DNA-B [`NC_001468.1`](https://www.ncbi.nlm.nih.gov/nuccore/NC_001468.1). Read names in the BLAST table were replaced with `<sample>_read<N>`, where `N` is the read's position in its FASTQ file.

## For facilitators

To rebuild the tables (for example after the `Training/` data changes), install `bwa`, `samtools`, `bcftools`, and BLAST+ in a conda environment, then run:

```bash
bash make_data.sh ~/Bioinformatic_Fridays/Training <output_folder>
```

Then update the expected outputs in the lessons, because the numbers will change.

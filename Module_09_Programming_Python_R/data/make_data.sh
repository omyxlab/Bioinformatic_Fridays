#!/bin/bash
# How the Module 9 practice tables were made.
#
# You do NOT need to run this script to follow the module: the finished
# tables are already in this folder. It is here so that every number in the
# lessons can be traced back to the Training/ data, and so that facilitators
# can rebuild the tables if the Training/ data changes.
#
# Tools: bwa, samtools, bcftools, blastn and makeblastdb (BLAST+), awk, curl.
# Usage: bash make_data.sh <path/to/Training> <output_folder>

set -euo pipefail

TRAINING=$1
OUT=$2
mkdir -p "$OUT/work"
cd "$OUT/work"

# ---------------------------------------------------------------------------
# 1) read_stats.tsv: one row per FASTQ file in Training/
#    mean_quality is the mean Phred score of all bases in the file.
# ---------------------------------------------------------------------------
cat > readstats.awk <<'EOF'
BEGIN{for(i=33;i<127;i++) ord[sprintf("%c",i)]=i-33; min=1e12}
NR%4==2{L=length($0); n++; b+=L; if(L<min)min=L; if(L>max)max=L; g=gsub(/[GCgc]/,"",$0); gc+=g}
NR%4==0{L=length($0); for(i=1;i<=L;i++) q+=ord[substr($0,i,1)]}
END{printf "%d\t%d\t%d\t%.1f\t%d\t%.1f\t%.1f\n", n, b, min, b/n, max, q/b, 100*gc/b}
EOF

{
  printf "file\tread_type\tnum_reads\ttotal_bases\tmin_len\tmean_len\tmax_len\tmean_quality\tgc_percent\n"
  for f in "$TRAINING"/short_reads/paired/*.fastq; do
    printf "%s\tillumina_paired\t" "$(basename "$f")"; awk -f readstats.awk "$f"
  done
  for f in "$TRAINING"/short_reads/unpaired/*.fastq.gz; do
    printf "%s\tillumina_single\t" "$(basename "$f")"; zcat "$f" | awk -f readstats.awk
  done
  for f in "$TRAINING"/long_reads/*.fastq; do
    printf "%s\tnanopore\t" "$(basename "$f")"; awk -f readstats.awk "$f"
  done
} > "$OUT/read_stats.tsv"

# ---------------------------------------------------------------------------
# 2) sample_metadata.csv: sample ID and condition, taken from the file names
# ---------------------------------------------------------------------------
{
  echo "sample_id,condition,read_file"
  for f in "$TRAINING"/short_reads/unpaired/*.fastq.gz; do
    b=$(basename "$f"); id=${b%%_*}; c=${b#*_}; c=${c%%.*}
    echo "$id,$c,$b"
  done
} > "$OUT/sample_metadata.csv"

# ---------------------------------------------------------------------------
# 3) long_read_lengths.tsv: one row per Nanopore read (length, mean Phred)
# ---------------------------------------------------------------------------
{
  printf "sample\tread_length\tmean_quality\n"
  for b in barcode57 barcode58 sample3; do
    awk -v s=$b 'BEGIN{for(i=33;i<127;i++) ord[sprintf("%c",i)]=i-33}
      NR%4==0{L=length($0); q=0; for(i=1;i<=L;i++) q+=ord[substr($0,i,1)];
              printf "%s\t%d\t%.1f\n", s, L, q/L}' "$TRAINING/long_reads/$b.fastq"
  done
} > "$OUT/long_read_lengths.tsv"

# ---------------------------------------------------------------------------
# 4) ebola_depth.tsv and ebola_variants.tsv
#    SRR1553607 (Ebola virus, Sierra Leone 2014) mapped to the 1976 Mayinga
#    reference genome AF086833.2.
# ---------------------------------------------------------------------------
curl -s "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=AF086833.2&rettype=fasta&retmode=text" > ebola_ref.fa
bwa index ebola_ref.fa
# Keep -t 4: bwa mem estimates insert sizes in batches whose size depends on
# the thread count, so a different -t gives slightly different alignments.
bwa mem -t 4 -R '@RG\tID:SRR1553607\tSM:SRR1553607' ebola_ref.fa \
    "$TRAINING"/short_reads/paired/SRR1553607_1.fastq \
    "$TRAINING"/short_reads/paired/SRR1553607_2.fastq \
  | samtools sort -o SRR1553607.bam -
samtools index SRR1553607.bam
samtools depth -a SRR1553607.bam > "$OUT/ebola_depth.tsv"

samtools faidx ebola_ref.fa
bcftools mpileup -Ou -f ebola_ref.fa -d 10000 SRR1553607.bam \
  | bcftools call -mv --ploidy 1 -Oz -o variants.vcf.gz
bcftools query -f '%CHROM\t%POS\t%REF\t%ALT\t%QUAL\t%INFO/DP\n' variants.vcf.gz \
  > "$OUT/ebola_variants.tsv"

# ---------------------------------------------------------------------------
# 5) acmv_blast.tsv: every Nanopore read searched against African cassava
#    mosaic virus DNA-A (NC_001467.1) and DNA-B (NC_001468.1)
# ---------------------------------------------------------------------------
for id in NC_001467.1 NC_001468.1; do
  curl -s "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=$id&rettype=fasta&retmode=text"
  sleep 1
done > acmv.fa
makeblastdb -in acmv.fa -dbtype nucl -out acmv
for b in barcode57 barcode58 sample3; do
  awk -v p=$b 'NR%4==1{n++; print ">"p"_read"n} NR%4==2{print}' "$TRAINING/long_reads/$b.fastq"
done > reads_all.fa
blastn -query reads_all.fa -db acmv -outfmt 6 -evalue 1e-10 \
       -max_target_seqs 5 -max_hsps 1 > "$OUT/acmv_blast.tsv"

# ---------------------------------------------------------------------------
# 6) ebola_genes.tsv: coding-region (CDS) coordinates of the seven Ebola
#    genes, copied by hand from the GenBank feature table of AF086833.2:
#    https://www.ncbi.nlm.nih.gov/nuccore/AF086833.2
#    GP is a joined CDS (6039..6923,6925..8068); its outer bounds are used.
# ---------------------------------------------------------------------------
printf "gene\tstart\tend\tproduct\n" > "$OUT/ebola_genes.tsv"
printf "NP\t470\t2689\tnucleoprotein\n" >> "$OUT/ebola_genes.tsv"
printf "VP35\t3129\t4151\tpolymerase cofactor VP35\n" >> "$OUT/ebola_genes.tsv"
printf "VP40\t4479\t5459\tmatrix protein VP40\n" >> "$OUT/ebola_genes.tsv"
printf "GP\t6039\t8068\tspike glycoprotein\n" >> "$OUT/ebola_genes.tsv"
printf "VP30\t8509\t9375\tminor nucleoprotein VP30\n" >> "$OUT/ebola_genes.tsv"
printf "VP24\t10345\t11100\tmembrane-associated protein VP24\n" >> "$OUT/ebola_genes.tsv"
printf "L\t11581\t18219\tRNA polymerase L\n" >> "$OUT/ebola_genes.tsv"

echo "Done. Tables written to $OUT"

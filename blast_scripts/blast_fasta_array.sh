#!/bin/bash
#$ -S /bin/sh
#$ -pe mthread 16
#$ -q sThM.q
#$ -l mres=256G,h_data=16G,h_vmem=16G,himem
#$ -cwd
#$ -j y
#$ -N blast_seqs_28S_corals
#$ -o /scratch/nmnh_ocean_dna/Biocode2/jobs/logs/blast_28S_corals/blast_seqs_28S_corals_$TASK_ID.log
#$ -m bea
#$ -M sctoth@ncsu.edu
#$ -t 1-148 -tc 40

module load bio/blast
indir="/scratch/nmnh_ocean_dna/Biocode2/genohub40000024/combined_runs/M997_Coral_1286/megahit_barrnap_euk_M997_CORAL1286_output/M997_Coral_1286_barrnap_28S"
blastdb="/scratch/dbs/blast/v5/nt"
basename_file="$indir/fasta_basenames.txt"

# Get the basename for this task from the list
base=$(sed -n "${SGE_TASK_ID}p" "$basename_file")
fasta="$indir/${base}.fasta"
outdir="$indir/${base}_blast_results"
mkdir -p "$outdir"
blastout="$outdir/${base}_blast.txt"

echo "Running BLAST for $fasta (task $SGE_TASK_ID)"

echo -e "query_id\tsubject_id\t%identity\talignment_length\tmismatches\tgap_opens\tq_start\tq_end\ts_start\ts_end\tevalue\tbit_score\ttaxid\tscientific_name\tsuperkingdom\tstaxonomy" > "$blastout"

blastn -query "$fasta" -db "$blastdb" \
    -outfmt "6 qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore staxids sscinames sskingdoms staxonomy" \
    -max_target_seqs 10 >> "$blastout"

echo "BLAST complete for $fasta"

echo "+ $(date) job $JOB_NAME task $SGE_TASK_ID done on $HOSTNAME"

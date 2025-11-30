#define all the sra accessions you are using first
sra_accessions=("SRR2221854" "SRR2221850" "SRR2221846" "SRR2221842" "SRR2221838" "SRR2221834")

#run the NCBI entrez query for metadata for each defined sra accession used in this problem
for srr in "${sra_accessions[@]}"; do
	echo "Fetching metadata for $srr...."
	esearch -db sra -query "$srr" | efetch -format runinfo > "${srr}_metadata.csv"
done

echo "CSV files saved for each SRR."



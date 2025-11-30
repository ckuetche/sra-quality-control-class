#this script is going to check the integrity of the accession files by comparing statistics in Galaxy and NCBI.
#the statistics I'll be checking is the number of bases and the number of reads to make sure it has not been unexpectedly truncated)

#load all the files into an array (not doing this manually)
#for the fastqc files - initialize the array
galaxy=()
for file in *_qc.txt; do
	galaxy+=("$file")
done

#print out the array to see the files (debugging)
echo "Files in galaxy array: ${galaxy[@]}" > check_integrity_output.txt

#for the ncbi files - initialize the array, do the same thing
ncbi=()
for file in *_metadata.csv; do
	ncbi+=("$file")
done
#print out the array to see the files (debugging)
echo "Files in ncbi array: ${ncbi[@]}" >> check_integrity_output.txt

#assuming the files are in alphabetical order, iterate over both arrays and analyze the elements
for i in "${!galaxy[@]}"; do
	fastqc_file="${galaxy[$i]}"
	ncbi_file="${ncbi[$i]}"
#retrieving global statistics from the ncbi file
	n_bases=$(awk 'BEGIN {FS=","} NR==2 {print $5}' "$ncbi_file") #the actual number of bases is in the second row, 5th field (column)
	n_reads=$(awk 'BEGIN {FS=","} NR==2 {print $4}' "$ncbi_file") #the actual number of spots (reads) is in the second row, 4th field (column)
#retrieving global statistics from the galaxy file
	g_bases_numeric=$(awk 'BEGIN {FS="\t"} NR==8 {print $2}' "$fastqc_file") #the actual number of bases is in the eighth row, 2nd field (column)
#galaxy returns the number of bases in Mbp, so convert back to base pairs by multiplying by E+06
	g_bases=$(echo "$g_bases_numeric * 1000000" | bc) #convert the value to base pairs
	g_reads=$(awk 'BEGIN {FS="\t"} NR==7 {print $2}' "$fastqc_file") #the actual number of reads (sequences) is in the seventh row, 2nd field (column)
#comparing the number of reads
	if [[ n_reads -ne g_reads ]]; then
		echo "The number of reads do not match between $fastqc_file and $ncbi_file: $g_reads vs $n_reads" >> check_integrity_output
	else
		echo "The number of reads match between $fastqc_file and $ncbi_file: $g_reads vs $n_reads" >> check_integrity_output.txt
	fi
#comparing the number of bases
	compare_bases=$(echo "$n_bases == $g_bases" | bc) #returns 1 if true, 0 if false
	
	if [[ $compare_bases -eq 1 ]]; then
	    echo "The number of bases match between $fastqc_file and $ncbi_file: $g_bases vs $n_bases" >> check_integrity_output.txt
    else
        echo "The number of bases do not match between $fastqc_file and $ncbi_file: $g_bases vs $n_bases" >> check_integrity_output.txt
    fi
	echo "------------------------" >> check_integrity_output.txt
done
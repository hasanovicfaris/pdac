#Create parent directory with folders for all file types, then create executable scripts that produce manifest files and download data
#To run it just run setup_tcga_paad.sh

# Parent directory
PARENT_DIR="tcga_paad"

# Declare subfolders and corresponding JSON/manifest names
declare -A FOLDERS_JSON_MANIFEST=(
  ["RNAseq_HTSeq"]="rnaseq_htseq.json manifest_rnaseq_htseq.txt"
  ["miRNA"]="mirna.json manifest_mirna.txt"
  ["Methylation"]="methylation.json manifest_methylation.txt"
  ["MAF"]="maf.json manifest_maf.txt"
  ["CNV"]="cnv.json manifest_cnv.txt"
)

# Create parent directory
mkdir -p "$PARENT_DIR"
echo "Parent directory created: $PARENT_DIR"

# Loop through each folder to create subfolders, JSONs, and manifests
for folder in "${!FOLDERS_JSON_MANIFEST[@]}"; do
    DIR_PATH="$PARENT_DIR/$folder"
    JSON_FILE="${FOLDERS_JSON_MANIFEST[$folder]%% *}"        # First word = JSON file
    MANIFEST_FILE="${FOLDERS_JSON_MANIFEST[$folder]##* }"   # Second word = manifest file

    # Create subfolder
    mkdir -p "$DIR_PATH"
    echo "Subfolder created: $DIR_PATH"

    # Create JSON file
    case $folder in
        "RNAseq_HTSeq")
            cat << 'EOF' > "$DIR_PATH/$JSON_FILE"
{
  "op": "and",
  "content": [
    {"op": "in","content":{"field":"cases.project.project_id","value":["TCGA-PAAD"]}},
    {"op": "in","content":{"field":"files.data_type","value":["Gene Expression Quantification"]}},
    {"op": "in","content":{"field":"files.analysis.workflow_type","value":["HTSeq - Counts"]}}
  ]
}
EOF
            ;;
        "miRNA")
            cat << 'EOF' > "$DIR_PATH/$JSON_FILE"
{
  "op": "and",
  "content": [
    {"op": "in","content":{"field":"cases.project.project_id","value":["TCGA-PAAD"]}},
    {"op": "in","content":{"field":"files.data_type","value":["miRNA Expression Quantification"]}}
  ]
}
EOF
            ;;
        "Methylation")
            cat << 'EOF' > "$DIR_PATH/$JSON_FILE"
{
  "op": "and",
  "content": [
    {"op": "in","content":{"field":"cases.project.project_id","value":["TCGA-PAAD"]}},
    {"op": "in","content":{"field":"files.data_type","value":["DNA Methylation"]}}
  ]
}
EOF
            ;;
        "MAF")
            cat << 'EOF' > "$DIR_PATH/$JSON_FILE"
{
  "op": "and",
  "content": [
    {"op": "in","content":{"field":"cases.project.project_id","value":["TCGA-PAAD"]}},
    {"op": "in","content":{"field":"files.data_type","value":["Masked Somatic Mutation"]}}
  ]
}
EOF
            ;;
        "CNV")
            cat << 'EOF' > "$DIR_PATH/$JSON_FILE"
{
  "op": "and",
  "content": [
    {"op": "in","content":{"field":"cases.project.project_id","value":["TCGA-PAAD"]}},
    {"op": "in","content":{"field":"files.data_type","value":["Copy Number Segment"]}}
  ]
}
EOF
            ;;
    esac
    echo "JSON file created: $DIR_PATH/$JSON_FILE"

    # Generate manifest using curl
    curl -s -X POST \
      -H "Content-Type: application/json" \
      -d @"$DIR_PATH/$JSON_FILE" \
      "https://api.gdc.cancer.gov/files?return_type=manifest" \
      > "$DIR_PATH/$MANIFEST_FILE"
    echo "Manifest file created: $DIR_PATH/$MANIFEST_FILE"

done

echo "All folders, JSONs, and manifests are ready!"


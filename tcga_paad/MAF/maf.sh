curl -X POST \
  -H "Content-Type: application/json" \
  -d '{
    "op":"and",
    "content":[
      {"op":"in","content":{"field":"cases.project.project_id","value":["TCGA-PAAD"]}},
      {"op":"in","content":{"field":"files.data_type","value":["Masked Somatic Mutation"]}}
    ]
  }' \
  "https://api.gdc.cancer.gov/files?return_type=manifest" \
  > manifest_maf.txt
  gdc-client download -m manifest_maf.txt

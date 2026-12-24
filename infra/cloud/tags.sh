#!/bin/bash
# Run once in Oracle Cloud Shell.
# Creates the tag namespace "ops", its two keys, the sandbox compartment and the tag defaults.
set -euo pipefail
T="$OCI_TENANCY"

ns=$(oci iam tag-namespace create --compartment-id "$T" --name ops \
  --description "Who a resource belongs to" --query data.id --raw-output)
sleep 10
project=$(oci iam tag create --tag-namespace-id "$ns" --name project \
  --description "Project the resource belongs to" --query data.id --raw-output)
env=$(oci iam tag create --tag-namespace-id "$ns" --name env \
  --description "prod = keep, sandbox = safe to delete" \
  --validator '{"validatorType":"ENUM","values":["prod","sandbox"]}' --query data.id --raw-output)
sandbox=$(oci iam compartment create --compartment-id "$T" --name sandbox \
  --description "Temporary experiments, empty when not in use" --query data.id --raw-output)
sleep 20

oci iam tag-default create --compartment-id "$T" --tag-definition-id "$project" --value homelab > /dev/null
oci iam tag-default create --compartment-id "$T" --tag-definition-id "$env" --value prod > /dev/null
oci iam tag-default create --compartment-id "$sandbox" --tag-definition-id "$env" --value sandbox > /dev/null

for c in "$T" "$sandbox"; do
  echo "--- new resources here get:"
  oci iam tag-default assemble-effective-tag-set --compartment-id "$c" \
    --query 'data[].{tag:"tag-definition-name",value:value}' --output table
done

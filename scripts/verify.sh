#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../infra"
rg=$(terraform output -raw resource_group)
vm=$(terraform output -raw vm_name)
st=$(terraform output -raw storage_account)
kv=$(terraform output -raw vault_name)
[[ $(az storage account show -g "$rg" -n "$st" --query publicNetworkAccess -o tsv) == Disabled ]]
[[ $(az storage account show -g "$rg" -n "$st" --query allowSharedKeyAccess -o tsv) == false ]]
[[ $(az keyvault show -g "$rg" -n "$kv" --query properties.publicNetworkAccess -o tsv) == Disabled ]]
[[ $(az keyvault show -g "$rg" -n "$kv" --query properties.enableRbacAuthorization -o tsv) == true ]]
[[ $(az vm show -g "$rg" -n "$vm" --query osProfile.linuxConfiguration.disablePasswordAuthentication -o tsv) == true ]]
nsg=$(az network nsg list -g "$rg" --query '[0].name' -o tsv)
[[ $(az network nsg rule show -g "$rg" --nsg-name "$nsg" -n DenyUnsolicitedInbound --query access -o tsv) == Deny ]]
echo "PASS: storage, vault, passwordless VM and deny-inbound checks"
az network private-endpoint list -g "$rg" --query '[].{name:name,status:provisioningState}' -o table
az monitor metrics alert list -g "$rg" --query '[].{name:name,enabled:enabled}' -o table

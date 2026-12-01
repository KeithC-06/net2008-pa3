#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if [ "${1:-}" = "destroy" ]; then
  terraform -chdir=infra destroy -auto-approve -input=false
  exit 0
fi

mkdir -p evidence

# 1. Build the image
docker build -t net2008-pa3:1.0 app/

# 2. Terraform
terraform -chdir=infra init -input=false
terraform -chdir=infra apply -auto-approve -input=false -no-color | tee evidence/terraform_apply.txt

# Wait for the one-shot app container and make sure it succeeded
exit_code="$(docker wait pa3-app)"
[ "$exit_code" = "0" ]

# 3. Ansible, twice, with the value read from the Terraform output
export STUDENT_ID_LAST4="$(terraform -chdir=infra output -raw student_id_last4)"
REPORT_URL="$(terraform -chdir=infra output -raw report_url)"
export ANSIBLE_NOCOLOR=1
export ANSIBLE_HOST_KEY_CHECKING=False

ansible-playbook -i ansible/inventory.ini ansible/site.yml
ansible-playbook -i ansible/inventory.ini ansible/site.yml | tee evidence/ansible_run2.txt
grep -Eq 'changed=0' evidence/ansible_run2.txt

# 4. Check the published report
python3 tools/check_report.py "$REPORT_URL" | tee evidence/check_report.txt
curl -fsS "$REPORT_URL/summary.json" -o evidence/summary.json

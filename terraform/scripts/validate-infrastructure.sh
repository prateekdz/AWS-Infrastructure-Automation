#!/usr/bin/env bash
set -euo pipefail

region="${AWS_REGION:-us-east-1}"

require_output() {
  terraform output -raw "$1"
}

vpc_id="$(require_output vpc_id)"
ec2_instance_id="$(require_output ec2_instance_id)"
elastic_ip="$(require_output elastic_ip)"
s3_bucket_name="$(require_output s3_bucket_name)"
iam_role_name="$(require_output iam_role_name)"
iam_instance_profile_name="$(require_output iam_instance_profile_name)"

aws ec2 describe-vpcs --region "$region" --vpc-ids "$vpc_id" --query 'Vpcs[0].State' --output text | grep -q available

subnet_count="$(aws ec2 describe-subnets --region "$region" --filters "Name=vpc-id,Values=$vpc_id" "Name=map-public-ip-on-launch,Values=true" --query 'length(Subnets)' --output text)"
test "$subnet_count" -eq 2

igw_count="$(aws ec2 describe-internet-gateways --region "$region" --filters "Name=attachment.vpc-id,Values=$vpc_id" --query 'length(InternetGateways)' --output text)"
test "$igw_count" -ge 1

route_table_id="$(require_output route_table_id)"
association_count="$(aws ec2 describe-route-tables --region "$region" --route-table-ids "$route_table_id" --query 'length(RouteTables[0].Associations[?Main!=`true`])' --output text)"
test "$association_count" -eq 2

default_route_count="$(aws ec2 describe-route-tables --region "$region" --route-table-ids "$route_table_id" --query 'length(RouteTables[0].Routes[?DestinationCidrBlock==`0.0.0.0/0`])' --output text)"
test "$default_route_count" -ge 1

instance_state="$(aws ec2 describe-instances --region "$region" --instance-ids "$ec2_instance_id" --query 'Reservations[0].Instances[0].State.Name' --output text)"
test "$instance_state" = "running"

associated_instance="$(aws ec2 describe-addresses --region "$region" --public-ips "$elastic_ip" --query 'Addresses[0].InstanceId' --output text)"
test "$associated_instance" = "$ec2_instance_id"

security_group="$(aws ec2 describe-security-groups --region "$region" --group-ids "$(terraform output -raw security_group_id)" --query 'SecurityGroups[0]' --output json)"
python3 - "$security_group" <<'PY'
import json, sys

group = json.loads(sys.argv[1])
ingress = group["IpPermissions"]
egress = group["IpPermissionsEgress"]

assert ingress and all(
    rule["IpProtocol"] == "tcp"
    and rule.get("FromPort") == rule.get("ToPort")
    and rule.get("FromPort") in (22, 80)
    for rule in ingress
)
assert any(rule.get("FromPort") == 80 for rule in ingress)
assert all(
    rule.get("FromPort") != 22
    or all(item["CidrIp"] != "0.0.0.0/0" for item in rule["IpRanges"])
    for rule in ingress
)

assert sorted((rule["FromPort"], rule["ToPort"]) for rule in egress) == [(80, 80), (443, 443)]
assert all(
    rule["IpProtocol"] == "tcp"
    and len(rule["IpRanges"]) == 1
    and rule["IpRanges"][0]["CidrIp"] == "0.0.0.0/0"
    for rule in egress
)
PY

aws iam get-role --role-name "$iam_role_name" >/dev/null
aws iam get-instance-profile --instance-profile-name "$iam_instance_profile_name" >/dev/null

aws s3api head-bucket --bucket "$s3_bucket_name"
test "$(aws s3api get-bucket-versioning --bucket "$s3_bucket_name" --query 'Status' --output text)" = "Enabled"

encryption_count="$(aws s3api get-bucket-encryption --bucket "$s3_bucket_name" --query 'length(ServerSideEncryptionConfiguration.Rules)' --output text)"
test "$encryption_count" -ge 1

public_block="$(aws s3api get-public-access-block --bucket "$s3_bucket_name" --output json)"
python3 - "$public_block" <<'PY'
import json, sys
block = json.loads(sys.argv[1])["PublicAccessBlockConfiguration"]
assert all(block[key] for key in (
    "BlockPublicAcls",
    "BlockPublicPolicy",
    "IgnorePublicAcls",
    "RestrictPublicBuckets",
))
PY

application_url="$(require_output application_url)"
status=""
for attempt in $(seq 1 30); do
  status="$(curl -sS -o /tmp/aws-infra-response.html -w '%{http_code}' --max-time 5 "$application_url" || true)"
  if test "$status" = "200"; then
    break
  fi
  sleep 10
done

test "$status" = "200"
grep -q "AWS Infrastructure Automation" /tmp/aws-infra-response.html
rm -f /tmp/aws-infra-response.html

printf 'Infrastructure validation passed: VPC=%s, EC2=%s, EIP=%s, S3=%s\n' \
  "$vpc_id" "$ec2_instance_id" "$elastic_ip" "$s3_bucket_name"

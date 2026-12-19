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

internet_gateway_id="$(require_output internet_gateway_id)"
attached_internet_gateway="$(aws ec2 describe-internet-gateways --region "$region" --filters "Name=attachment.vpc-id,Values=$vpc_id" --query 'InternetGateways[0].InternetGatewayId' --output text)"
test "$attached_internet_gateway" = "$internet_gateway_id"

route_table_id="$(require_output route_table_id)"
association_count="$(aws ec2 describe-route-tables --region "$region" --route-table-ids "$route_table_id" --query 'length(RouteTables[0].Associations[?Main!=`true`])' --output text)"
test "$association_count" -eq 2

route_gateway="$(aws ec2 describe-route-tables --region "$region" --route-table-ids "$route_table_id" --query 'RouteTables[0].Routes[?DestinationCidrBlock==`0.0.0.0/0`].GatewayId | [0]' --output text)"
test "$route_gateway" = "$internet_gateway_id"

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

assert len(ingress) in (1, 2) and all(
    rule["IpProtocol"] == "tcp"
    and rule.get("FromPort") == rule.get("ToPort")
    and rule.get("FromPort") in (22, 80)
    and not rule.get("Ipv6Ranges", [])
    and not rule.get("PrefixListIds", [])
    and not rule.get("UserIdGroupPairs", [])
    for rule in ingress
)
http_rules = [rule for rule in ingress if rule.get("FromPort") == 80]
ssh_rules = [rule for rule in ingress if rule.get("FromPort") == 22]
assert len(http_rules) == 1
assert len(http_rules[0]["IpRanges"]) == 1
assert http_rules[0]["IpRanges"][0]["CidrIp"] == "0.0.0.0/0"
assert len(ssh_rules) <= 1
assert all(
    len(rule["IpRanges"]) == 1
    and rule["IpRanges"][0]["CidrIp"] != "0.0.0.0/0"
    for rule in ssh_rules
)

assert len(egress) == 2
assert sorted((rule["FromPort"], rule["ToPort"]) for rule in egress) == [(80, 80), (443, 443)]
assert all(
    rule["IpProtocol"] == "tcp"
    and len(rule["IpRanges"]) == 1
    and rule["IpRanges"][0]["CidrIp"] == "0.0.0.0/0"
    and not rule.get("Ipv6Ranges", [])
    and not rule.get("PrefixListIds", [])
    and not rule.get("UserIdGroupPairs", [])
    for rule in egress
)
PY

role_trust="$(aws iam get-role --role-name "$iam_role_name" --query 'Role.AssumeRolePolicyDocument' --output json)"
python3 - "$role_trust" <<'PY'
import json, sys

policy = json.loads(sys.argv[1])
for statement in policy["Statement"]:
    actions = statement.get("Action", [])
    services = statement.get("Principal", {}).get("Service", [])
    if isinstance(actions, str):
        actions = [actions]
    if isinstance(services, str):
        services = [services]
    if (
        statement.get("Effect") == "Allow"
        and "sts:AssumeRole" in actions
        and "ec2.amazonaws.com" in services
    ):
        break
else:
    raise AssertionError("EC2 assume-role trust is missing")
PY

inline_policy_count="$(aws iam list-role-policies --role-name "$iam_role_name" --query 'length(PolicyNames)' --output text)"
attached_policy_count="$(aws iam list-attached-role-policies --role-name "$iam_role_name" --query 'length(AttachedPolicies)' --output text)"
test "$inline_policy_count" -eq 0
test "$attached_policy_count" -eq 0

profile_roles="$(aws iam get-instance-profile --instance-profile-name "$iam_instance_profile_name" --query 'InstanceProfile.Roles[].RoleName' --output json)"
python3 - "$profile_roles" "$iam_role_name" <<'PY'
import json, sys
assert sys.argv[2] in json.loads(sys.argv[1])
PY

aws s3api head-bucket --bucket "$s3_bucket_name"
test "$(aws s3api get-bucket-versioning --bucket "$s3_bucket_name" --query 'Status' --output text)" = "Enabled"

encryption_algorithm="$(aws s3api get-bucket-encryption --bucket "$s3_bucket_name" --query 'ServerSideEncryptionConfiguration.Rules[0].ApplyServerSideEncryptionByDefault.SSEAlgorithm' --output text)"
test "$encryption_algorithm" = "AES256"

object_ownership="$(aws s3api get-bucket-ownership-controls --bucket "$s3_bucket_name" --query 'OwnershipControls.Rules[0].ObjectOwnership' --output text)"
test "$object_ownership" = "BucketOwnerEnforced"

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
response_file="$(mktemp)"
trap 'rm -f "$response_file"' EXIT
status=""
for attempt in $(seq 1 30); do
  if status="$(curl -sS -o "$response_file" -w '%{http_code}' --max-time 5 "$application_url")"; then
    if test "$status" = "200"; then
      break
    fi
  else
    status="000"
  fi
  sleep 10
done

test "$status" = "200"
grep -q "AWS Infrastructure Automation" "$response_file"

printf 'Infrastructure validation passed: VPC=%s, EC2=%s, EIP=%s, S3=%s\n' \
  "$vpc_id" "$ec2_instance_id" "$elastic_ip" "$s3_bucket_name"

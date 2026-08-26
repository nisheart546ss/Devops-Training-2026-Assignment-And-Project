#!/bin/bash
echo "--- VPC Audit: $(date) ---" >> /var/log/vpc_audit.log
aws ec2 describe-nat-gateways --query 'NatGateways[*].[NatGatewayId, State]' --output text >> /var/log/vpc_audit.log
aws ec2 describe-instances --query 'Reservations[*].Instances[*].[InstanceId, State.Name]' --output text >> /var/log/vpc_audit.log*/15 * * * * /path/to/audit_vpc.sh
# Total requests
wc -l access.log

# Unique IPs
awk '{print $1}' access.log | sort | uniq | wc -l

# Top 5 requesting IPs
awk '{print $1}' access.log | sort | uniq -c | sort -nr | head -n 5

# All HTTP 500 responses (Assuming status code is the 9th field)
awk '$9 == 500' access.log

# IP-redacted version of the log
sed -E 's/([0-9]{1,3}\.){3}[0-9]{1,3}/[REDACTED_IP]/g' access.log > redacted_access.log

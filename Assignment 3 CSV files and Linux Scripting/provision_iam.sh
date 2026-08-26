#!/bin/bash

INPUT="users.csv"
LOG="provision.log"
ERROR="errors.log"

> "$LOG"
> "$ERROR"

sed -i 's/\r$//' "$INPUT"
sed -i 's/[[:space:]]*$//' "$INPUT"

TOTAL=$(($(wc -l < "$INPUT") - 1))

echo "Processing $TOTAL users..."

valid=0
rejected=0

echo "VALIDATION SUMMARY" | tee -a "$LOG"

while IFS=, read -r username department access_level
do
    if [ "$username" = "username" ]; then
        continue
    fi

    if ! echo "$username" | grep -qE '^[a-z]+\.[a-z]+$'; then
        echo "REJECTED: $username - invalid username" | tee -a "$LOG"
        rejected=$((rejected+1))
        continue
    fi

    if [ -z "$department" ]; then
        echo "REJECTED: $username - missing department" | tee -a "$LOG"
        rejected=$((rejected+1))
        continue
    fi

    if ! echo "$access_level" | grep -qE '^(readonly|poweruser|admin)$'; then
        echo "REJECTED: $username - invalid access_level" | tee -a "$LOG"
        rejected=$((rejected+1))
        continue
    fi

    echo "VALID: $username" | tee -a "$LOG"
    valid=$((valid+1))

done < "$INPUT"

echo ""
echo "Valid rows: $valid"
echo "Rejected rows: $rejected"

while IFS=, read -r username department access_level
do
    if [ "$username" = "username" ]; then
        continue
    fi

    if ! echo "$username" | grep -qE '^[a-z]+\.[a-z]+$' ||
       [ -z "$department" ] ||
       ! echo "$access_level" | grep -qE '^(readonly|poweruser|admin)$'; then
        continue
    fi

    if aws iam get-user --user-name "$username" >/dev/null 2>&1; then
        echo "SKIPPED: already exists - $username" | tee -a "$LOG"
        continue
    fi

    aws iam create-user --user-name "$username" >/dev/null 2>>"$ERROR"

    if [ $? -ne 0 ]; then
        echo "FAILED: $username - user creation" | tee -a "$LOG"
        continue
    fi

    if [ "$access_level" = "readonly" ]; then
        POLICY="ReadOnlyAccess"
        ARN="arn:aws:iam::aws:policy/ReadOnlyAccess"

    elif [ "$access_level" = "poweruser" ]; then
        POLICY="PowerUserAccess"
        ARN="arn:aws:iam::aws:policy/PowerUserAccess"

    else
        POLICY="Custom-${department}-Admin"

        cat > /tmp/policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject",
        "s3:ListBucket"
      ],
      "Resource": [
        "arn:aws:s3:::${department}-bucket",
        "arn:aws:s3:::${department}-bucket/*"
      ]
    }
  ]
}
EOF

        aws iam create-policy \
        --policy-name "$POLICY" \
        --policy-document file:///tmp/policy.json \
        >/dev/null 2>>"$ERROR"

        if [ $? -ne 0 ]; then
            echo "FAILED: $username - policy creation" | tee -a "$LOG"
            continue
        fi

        ARN=$(aws iam get-policy \
        --policy-arn "arn:aws:iam::$(aws sts get-caller-identity --query Account --output text):policy/$POLICY" \
        --query 'Policy.Arn' \
        --output text 2>>"$ERROR")
    fi

    aws iam attach-user-policy \
        --user-name "$username" \
        --policy-arn "$ARN" \
        >/dev/null 2>>"$ERROR"

    if [ $? -ne 0 ]; then
        echo "FAILED: $username - policy attachment" | tee -a "$LOG"
        continue
    fi

    echo "SUCCESS: $username | $POLICY" | tee -a "$LOG"

done < "$INPUT"

echo ""
echo "========== FINAL REPORT =========="

echo "Total users processed:"
grep -E '^(SUCCESS|FAILED|SKIPPED)' "$LOG" | wc -l

echo "Successful creations:"
grep '^SUCCESS' "$LOG" | wc -l

echo "Failures:"
grep '^FAILED' "$LOG" | wc -l

echo ""
echo "Username        | Policy"
echo "----------------|-------------------------"

grep '^SUCCESS' "$LOG" | awk -F'[:|]' '{gsub(/ /,"",$2); print $2 " | " $3}' | column -t -s '|'

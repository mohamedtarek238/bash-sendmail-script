#!/bin/bash
# Usage: ./sendmail_with_cover.sh recipients.txt "Subject" coverletter.txt CV.pdf mail.log

if [ $# -ne 5 ]; then
  echo "Usage: $0 recipients.txt \"Subject\" coverletter.txt CV.pdf logfile"
  exit 1
fi

recipients_file="$1"
subject="$2"
cover_file="$3"
cv_file="$4"
log_file="$5"

if [ ! -f "$recipients_file" ]; then
  echo "Recipients file not found!"
  exit 2
fi

if [ ! -f "$cover_file" ]; then
  echo "Cover letter file not found!"
  exit 3
fi

if [ ! -f "$cv_file" ]; then
  echo "CV file not found!"
  exit 4
fi

# Get sender email from .msmtprc
FROM=$(grep -E '^from[[:space:]]+' ~/.msmtprc | awk '{print $2}')

# detect file type (optional)
mime_type=$(file --brief --mime-type "$cv_file" 2>/dev/null || echo "application/pdf")
filename=$(basename "$cv_file")

boundary="====BOUNDARY_$(date +%s%N)===="

while IFS= read -r to || [ -n "$to" ]; do
  to=$(echo "$to" | xargs)
  [ -z "$to" ] && continue

  {
    echo "From: $FROM"
    echo "To: $to"
    echo "Subject: $subject"
    echo "MIME-Version: 1.0"
    echo "Content-Type: multipart/mixed; boundary=\"$boundary\""
    echo
    echo "This is a multipart message in MIME format."
    echo
    echo "--$boundary"
    echo "Content-Type: text/plain; charset=\"utf-8\""
    echo "Content-Transfer-Encoding: 7bit"
    echo
    cat "$cover_file"
    echo
    echo "--$boundary"
    echo "Content-Type: $mime_type; name=\"$filename\""
    echo "Content-Transfer-Encoding: base64"
    echo "Content-Disposition: attachment; filename=\"$filename\""
    echo
    base64 "$cv_file"
    echo
    echo "--$boundary--"
  } | msmtp --from=default -t

  if [ $? -eq 0 ]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] SENT to $to" >> "$log_file"
    echo " Sent to $to"
  else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] FAILED to $to" >> "$log_file"
    echo " Failed to $to"
  fi
done < "$recipients_file"


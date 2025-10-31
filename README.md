# Sendmail with Cover Letter (Bash)

This script sends emails using Gmail (via msmtp) to multiple recipients.  
It supports attaching a CV (PDF) and including a custom Cover Letter in the message body.

## Usage

```bash
./sendmail_with_cover.sh recipients.txt "Subject" coverletter.txt CV.pdf mail.log



./sendmail_with_cover.sh recipients.txt "System Administrator Application - Mohamed Tarek" coverletter.txt CV.pdf mail.log


Requirements


CentOS 9 (or similar Linux)

msmtp, base64, file

A configured ~/.msmtprc file for Gmai

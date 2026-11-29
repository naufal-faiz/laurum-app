"""Deliver one approved staging fixture through Gmail SMTP."""

import json
import os
import smtplib
import ssl
import sys
from email.message import EmailMessage


def main():
    payload = json.load(sys.stdin)
    sender = os.environ["LAURUM_STAGING_GMAIL_USER"]
    recipient = os.environ["LAURUM_STAGING_EMAIL_RECIPIENT"]
    if payload["email"].casefold() != recipient.casefold():
        raise ValueError("Unexpected staging recipient")

    message = EmailMessage()
    message["From"] = sender
    message["To"] = recipient
    message["Subject"] = payload["Subject"]
    message.set_content(payload["Text"])
    app_password = "".join(os.environ["LAURUM_STAGING_GMAIL_APP_PASSWORD"].split())
    with smtplib.SMTP_SSL("smtp.gmail.com", 465, context=ssl.create_default_context(), timeout=10) as smtp:
        smtp.login(sender, app_password)
        smtp.send_message(message)


if __name__ == "__main__":
    try:
        main()
    except Exception as error:
        print(f"Staging Gmail delivery failed: {type(error).__name__}", file=sys.stderr)
        sys.exit(1)

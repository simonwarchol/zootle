"""AWS Lambda entry point: serves the Flask app in app.py behind a Lambda function URL."""
from apig_wsgi import make_lambda_handler

from app import app


def _static_max_age(filename):
    # Let CloudFront and browsers cache files from assets/ for an hour. send_file
    # calls this with no filename for the generated .bib, which keeps it uncached.
    return 3600 if filename else None


app.get_send_file_max_age = _static_max_age

handler = make_lambda_handler(app, binary_support=True)

# zootle
Zootle generates download links for Zotero groups containing more than 100 entries. 
These links can be used to sync bibliographies with Overleaf.

Check out the app @ [https://zootle.me/](https://zootle.me/).

## Running locally

```bash
uv run --with-requirements requirements.txt python app.py
```

Then open http://127.0.0.1:5000.

## Deployment

zootle.me runs the Flask app in `app.py` on AWS Lambda (`lambda_handler.py`) behind CloudFront.
CloudFront caches the page and `assets/`; `/bib` is never cached, because its URL can carry a private Zotero key.
The stack is defined in `infra/template.yaml`.

Every push to `master` deploys automatically through GitHub Actions (`.github/workflows/deploy.yml`), then checks
that zootle.me still serves a `.bib`. Changes that only touch Markdown files are skipped. You can also run the workflow
by hand from the Actions tab.
The workflow signs in to AWS without stored keys: it assumes the `zootle-github-deploy` role, which only pushes to
`master` of this repository can use. That role is defined in `infra/github-deploy-role.yaml` and was created once by hand:

```bash
aws cloudformation deploy --stack-name zootle-github-deploy --template-file infra/github-deploy-role.yaml --capabilities CAPABILITY_NAMED_IAM --region us-east-1
```

To deploy from your own machine instead (needs the AWS CLI, SAM CLI and `uv`):

```bash
./infra/deploy.sh
```

The Route 53 records for `zootle.me` and `www.zootle.me` are not in the stack: they are alias A/AAAA records
pointing at the distribution (the stack's `DistributionDomainName` output).

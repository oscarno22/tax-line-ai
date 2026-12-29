AWS_REGION      ?= us-east-1
BOOTSTRAP_STACK := tax-line-ai-bootstrap

.PHONY: layer bootstrap format lint test-invoice test-grocery test-household test-scan

format:
	uv run ruff format .

lint:
	uv run ruff check --fix .

layer:
	uv export --no-dev --no-hashes -o layer/requirements.txt
	uv pip install \
		-r layer/requirements.txt \
		--target layer/python \
		--python-version 3.12

bootstrap:
	aws cloudformation deploy \
		--template-file bootstrap.yaml \
		--stack-name $(BOOTSTRAP_STACK) \
		--capabilities CAPABILITY_NAMED_IAM \
		--region $(AWS_REGION)

FILE ?= sample_invoices/grocery_invoice.pdf
test-invoice:
	uv run python scripts/test_invoice.py "$(FILE)"

test-grocery:
	uv run python scripts/test_invoice.py sample_invoices/grocery_invoice.pdf

test-household:
	uv run python scripts/test_invoice.py sample_invoices/household_invoice.pdf

test-scan:
	uv run python scripts/test_invoice.py sample_invoices/scanned_invoice.pdf

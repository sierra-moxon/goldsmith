.PHONY: setup docs serve deploy clean

setup:
	bash setup.sh

docs:
	.venv/bin/mkdocs build

serve:
	.venv/bin/mkdocs serve

deploy:
	.venv/bin/mkdocs gh-deploy --force

clean:
	rm -rf site/

SHELL := /bin/sh

.DEFAULT_GOAL := help

VERSION_FILE := .version-build
IMAGE_NAME := einherji/openttd-grx-builder
GIT_BRANCH := main

-include $(VERSION_FILE)
VERSION_TAG := $(VERSION)-$(BUILD)
RELEASE_TAG := v$(VERSION_TAG)

COMMIT_MSG ?=
RELEASE_DESC ?=
RELEASE_DESC_FILE ?=
SRC_REPO ?=

.PHONY: help release release-file release-dry-run push release-notes release-notes-file bump-version print-version docker-build docker-push

help:
	@printf '%s\n' \
		'Targets:' \
		'  make release RELEASE_DESC="..."' \
		'  make release-file RELEASE_DESC_FILE=path/to/notes.md' \
		'  make release-dry-run RELEASE_DESC="..."' \
		'  make print-version' \
		'  make docker-build SRC_REPO=...' \
		'  make docker-push SRC_REPO=...' \
		'' \
		'Variables:' \
		'  RELEASE_DESC      GitHub release body (markdown)' \
		'  RELEASE_DESC_FILE markdown file for release body' \
		'  SRC_REPO          source repository URL for the build container'

print-version:
	@printf '%s\n' "$(VERSION_TAG)"

commit:
	@test -n "$(COMMIT_MSG)" || (printf '%s\n' 'COMMIT_MSG is required' >&2; exit 1)
	@git add -A
	@git commit -m "$(COMMIT_MSG)"

push:
	@git push origin $(GIT_BRANCH)

release-notes:
	@test -n "$(RELEASE_DESC)" || (printf '%s\n' 'RELEASE_DESC is required' >&2; exit 1)

release-notes-file:
	@test -n "$(RELEASE_DESC_FILE)" || (printf '%s\n' 'RELEASE_DESC_FILE is required' >&2; exit 1)
	@test -f "$(RELEASE_DESC_FILE)" || (printf '%s\n' 'RELEASE_DESC_FILE does not exist' >&2; exit 1)

docker-build:
	@test -n "$(SRC_REPO)" || (printf '%s\n' 'SRC_REPO is required' >&2; exit 1)
	@docker build -t $(IMAGE_NAME):latest -t $(IMAGE_NAME):$(VERSION_TAG) .

docker-push:
	@test -n "$(SRC_REPO)" || (printf '%s\n' 'SRC_REPO is required' >&2; exit 1)
	@docker push $(IMAGE_NAME):latest
	@docker push $(IMAGE_NAME):$(VERSION_TAG)

release: release-notes push docker-build docker-push
	@gh release create "$(RELEASE_TAG)" --title "$(RELEASE_TAG)" --notes "$(RELEASE_DESC)"; \
	$(MAKE) bump-version; \
	git add $(VERSION_FILE); \
	git commit -m "Bump build version"; \
	git push origin $(GIT_BRANCH)

release-file: release-notes-file push docker-build docker-push
	@gh release create "$(RELEASE_TAG)" --title "$(RELEASE_TAG)" --notes-file "$(RELEASE_DESC_FILE)"; \
	$(MAKE) bump-version; \
	git add $(VERSION_FILE); \
	git commit -m "Bump build version"; \
	git push origin $(GIT_BRANCH)

release-dry-run: release-notes
	@printf '%s\n' "release tag: $(RELEASE_TAG)"
	@printf '%s\n' "docker image: $(IMAGE_NAME):latest"
	@printf '%s\n' "docker image: $(IMAGE_NAME):$(VERSION_TAG)"
	@printf '%s\n' "release notes preview:"
	@printf '%s\n' "$(RELEASE_DESC)"

bump-version:
	@python3 bump.py
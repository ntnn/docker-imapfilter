DOCKER ?= docker
GO ?= go

IMAPFILTER_COMMIT ?= d639e06dc205bd635de5a7432a1ac597e28a5b6c
IMAPFILTER_TAG ?= v2.8.7

IMAGES ?= imapfilter
# for local builds PLATFORMS should be empty and OUTPUT must be --load,
# otherwise the build container only builds and then discards the
# artifact, while setting both PLATFORMS and --load fails when docker
# uses its old container storage instead of containerd
PLATFORMS ?=
OUTPUT ?= --load

COMMIT ?= $(shell git rev-parse --short HEAD)

MAIN_TAGS ?= latest main sha-$(COMMIT)
MAIN_REFS := $(foreach image,$(IMAGES),$(foreach tag,$(MAIN_TAGS),$(image):$(tag)))

TAG_TAGS ?= latest-tag main-tag $(IMAPFILTER_TAG) sha-$(COMMIT)-tag
TAG_REFS := $(foreach image,$(IMAGES),$(foreach tag,$(TAG_TAGS),$(image):$(tag)))

BUILD_ARGS := $(OUTPUT) $(addprefix --platform ,$(PLATFORMS))

# default first runs the tests and then builds an image with the latest
# imapfilter release
.PHONY: default
default: test build

print-%:
	@echo ${$*}

# build against latest master branch of imapfilter
.PHONY: build-main
build-main:
	$(DOCKER) build $(BUILD_ARGS) \
		--build-arg imapfilter_spec=$(IMAPFILTER_COMMIT) \
		$(addprefix -t ,$(MAIN_REFS)) \
		.

# build against the latest release of imapfilter
.PHONY: build build-tag
build: build-tag
build-tag:
	$(DOCKER) build $(BUILD_ARGS) \
		--build-arg imapfilter_spec=$(IMAPFILTER_TAG) \
		$(addprefix -t ,$(TAG_REFS)) \
		.

# run tests
.PHONY: test
test:
	$(GO) test ./...

DOCKER ?= docker
GO ?= go

IMAPFILTER_COMMIT ?= d639e06dc205bd635de5a7432a1ac597e28a5b6c
IMAPFILTER_TAG ?= v2.8.7

IMAGES ?= ntnn/imapfilter ghcr.io/ntnn/docker-imapfilter
IMAGES_MORE ?=
IMAGES_AGG ?= $(IMAGES) $(IMAGES_MORE)

COMMIT ?=
PLATFORMS ?= linux/amd64,linux/arm64,linux/arm/v7

MAIN_TAGS ?= latest main $(COMMIT)
MAIN_REFS := $(foreach image,$(IMAGES),$(foreach tag,$(MAIN_TAGS),$(image):$(tag)))

TAG_TAGS ?= latest-tag $(IMAPFILTER_TAG) $(COMMIT)-tag
TAG_REFS := $(foreach image,$(IMAGES),$(foreach tag,$(TAG_TAGS),$(image):$(tag)))

print-%:
	@echo ${$*}

build-main:
	$(DOCKER) build \
		--platform $(PLATFORMS) \
		--build-arg imapfilter_spec=$(IMAPFILTER_COMMIT) \
		$(addprefix -t ,$(MAIN_REFS)) \
		.

build-tag:
	$(DOCKER) build \
		--platform $(PLATFORMS) \
		--build-arg imapfilter_spec=$(IMAPFILTER_TAG) \
		$(addprefix -t ,$(TAG_REFS)) \
		.

test:
	$(GO) test ./...

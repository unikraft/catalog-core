IMAGE ?= go-httpbin-catalog-core-rootfs
CONTAINER ?= go-httpbin-catalog-core-extract
ROOTFS_DIR := extracted_rootfs

.PHONY: all clean

all: $(ROOTFS_DIR)/go-httpbin

$(ROOTFS_DIR)/go-httpbin: Dockerfile
	docker rm -f $(CONTAINER) >/dev/null 2>&1 || true
	DOCKER_BUILDKIT=1 docker build -t $(IMAGE) .
	docker create --name $(CONTAINER) $(IMAGE)
	mkdir -p $(ROOTFS_DIR)
	docker cp $(CONTAINER):/src/dist/go-httpbin $(ROOTFS_DIR)/go-httpbin
	docker rm -f $(CONTAINER)
	chmod +x $(ROOTFS_DIR)/go-httpbin

clean:
	rm -rf $(ROOTFS_DIR)

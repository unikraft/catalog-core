ROOTFS_DIR := ./extracted_rootfs
DOCKER_IMAGE := httpserver-rust1.75-catalog-core-rootfs
CONTAINER := httpserver-rust1.75-catalog-core-rootfs-ct
PLATFORM := linux/amd64

.PHONY: all clean

all:
	docker build --platform $(PLATFORM) -t $(DOCKER_IMAGE) .
	-docker rm -f $(CONTAINER)
	docker create --platform $(PLATFORM) --name $(CONTAINER) $(DOCKER_IMAGE) /server
	docker export --output=rootfs.tar $(CONTAINER)
	mkdir -p $(ROOTFS_DIR)
	tar -xf rootfs.tar -C $(ROOTFS_DIR)
	# Drop what docker export adds on its own: the server needs none of it.
	rm -rf $(ROOTFS_DIR)/.dockerenv $(ROOTFS_DIR)/etc $(ROOTFS_DIR)/proc $(ROOTFS_DIR)/sys $(ROOTFS_DIR)/dev
	rm -f rootfs.tar
	docker rm $(CONTAINER)

clean:
	rm -rf $(ROOTFS_DIR) rootfs.tar
	-docker rm -f $(CONTAINER)

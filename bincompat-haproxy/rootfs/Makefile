IMAGE = haproxy-rootfs
CONTAINER = haproxy-rootfs-ct
PLATFORM = linux/amd64

.PHONY: all clean

all:
	docker build --platform $(PLATFORM) -t $(IMAGE) .
	-docker rm -f $(CONTAINER)
	docker create --platform $(PLATFORM) --name $(CONTAINER) $(IMAGE) /usr/bin/haproxy
	docker export --output=rootfs.tar $(CONTAINER)
	tar -xf rootfs.tar -C .
	rm -f rootfs.tar
	docker rm $(CONTAINER)
	rm -f .dockerenv etc/hostname etc/hosts etc/mtab etc/resolv.conf

clean:
	rm -rf usr lib lib64 rootfs.tar
	-docker rm -f $(CONTAINER)

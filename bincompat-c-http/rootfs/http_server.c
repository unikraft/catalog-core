/* SPDX-License-Identifier: BSD-3-Clause */
/*
 * Copyright (c) 2023, Unikraft GmbH and the Unikraft Authors.
 */

#include <stdio.h>
#include <string.h>
#include <sys/socket.h>
#include <arpa/inet.h>
#include <unistd.h>
#include <errno.h>

#define LISTEN_PORT 8080
static const char reply[] = "HTTP/1.1 200 OK\r\n" \
			    "Content-Type: text/html\r\n" \
			    "Content-Length: 14\r\n" \
			    "Connection: close\r\n" \
			    "\r\n" \
			    "Hello, World!\n";

#define BUFLEN 2048
static char recvbuf[BUFLEN];

/* Send the full buffer, retrying on short writes and on EINTR. */
static int write_all(int fd, const char *buf, size_t len)
{
	size_t sent = 0;
	ssize_t n;

	while (sent < len) {
		n = write(fd, buf + sent, len - sent);
		if (n < 0) {
			if (errno == EINTR)
				continue;
			return -1;
		}
		sent += n;
	}

	return 0;
}

int main(int argc __attribute__((unused)),
	 char *argv[] __attribute__((unused)))
{
	int rc = 0;
	int srv = -1, client;
	struct sockaddr_in srv_addr = { 0 };

	srv = socket(AF_INET, SOCK_STREAM, 0);
	if (srv < 0) {
		fprintf(stderr, "Failed to create socket: %d\n", errno);
		rc = -1;
		goto out;
	}

	srv_addr.sin_family = AF_INET;
	srv_addr.sin_addr.s_addr = INADDR_ANY;
	srv_addr.sin_port = htons(LISTEN_PORT);

	rc = bind(srv, (struct sockaddr *) &srv_addr, sizeof(srv_addr));
	if (rc < 0) {
		fprintf(stderr, "Failed to bind socket: %d\n", errno);
		rc = -1;
		goto out;
	}

	/* Accept one simultaneous connection */
	rc = listen(srv, 1);
	if (rc < 0) {
		fprintf(stderr, "Failed to listen on socket: %d\n", errno);
		rc = -1;
		goto out;
	}

	printf("Listening on port %d...\n", LISTEN_PORT);
	while (1) {
		client = accept(srv, NULL, 0);
		if (client < 0) {
			fprintf(stderr,
				"Failed to accept incoming connection: %d\n",
				errno);
			rc = -1;
			goto out;
		}

		/*
		 * Receive the request. Its contents are not parsed: any
		 * request gets the same reply.
		 */
		if (read(client, recvbuf, BUFLEN) < 0) {
			fprintf(stderr, "Failed to receive request: %d\n",
				errno);
			close(client);
			continue;
		}

		/* Send reply */
		if (write_all(client, reply, sizeof(reply) - 1) < 0)
			fprintf(stderr, "Failed to send a reply: %d\n", errno);
		else
			printf("Sent a reply\n");

		/* Close connection */
		close(client);
	}

out:
	if (srv >= 0)
		close(srv);
	return rc;
}

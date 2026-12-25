FROM python:3.13.14 AS base

FROM scratch

COPY --from=base /usr/local/lib/python3.13 /usr/local/lib/python3.13

COPY ./hello.py /app/hello.py

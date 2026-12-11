FROM ruby:4.0.6 AS base

# Ruby extensions are statically linked into the unikernel. Shared objects
# left in the load path would be picked up first and fail to load.
# Remove them in a stage that runs on the build platform, so that building the
# filesystem for another architecture does not require emulation.
FROM --platform=$BUILDPLATFORM busybox:1.36 AS strip

COPY --from=base /usr/local/lib/ruby /usr/local/lib/ruby

RUN find /usr/local/lib/ruby -name '*.so' -delete

FROM scratch

COPY --from=strip /usr/local/lib/ruby /usr/local/lib/ruby

COPY ./helloworld.rb /app/helloworld.rb

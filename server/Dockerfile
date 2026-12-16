# The reference server as a small image: an AOT-compiled binary on the minimal runtime the
# Dart image provides, with no shell and no SDK. Built from the repo root, because the
# server depends on the package through the workspace.
FROM dart:3.14.3 AS build
WORKDIR /app

# Dependencies first, so editing code doesn't refetch them.
COPY pubspec.yaml pubspec.lock ./
COPY packages/starter_package/pubspec.yaml packages/starter_package/
COPY server/pubspec.yaml server/
RUN dart pub get --enforce-lockfile

COPY packages/starter_package/ packages/starter_package/
COPY server/ server/
RUN dart pub get --enforce-lockfile --offline \
  && dart compile exe server/bin/server.dart -o /app/server.bin

FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /app/server.bin /app/server
# Not root: nobody's uid and gid. The binary needs no file access.
USER 65534:65534
ENV PORT=8080
EXPOSE 8080
HEALTHCHECK --interval=5s --timeout=3s --start-period=5s --retries=10 CMD ["/app/server", "healthcheck"]
ENTRYPOINT ["/app/server"]

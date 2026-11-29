FROM ruby:3.4.12-alpine3.24@sha256:68d60620b4458fc58c1e1d04a79ee26b85564fdd5387f3071ae077e2c56ae766 AS build
WORKDIR /app
COPY Gemfile Gemfile.lock ./
RUN apk add --no-cache build-base \
 && bundle config set without test \
 && bundle config set frozen true \
 && bundle install --jobs 4 \
 && rm -rf /usr/local/bundle/cache

FROM ruby:3.4.12-alpine3.24@sha256:68d60620b4458fc58c1e1d04a79ee26b85564fdd5387f3071ae077e2c56ae766
WORKDIR /app
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY Gemfile Gemfile.lock ./
COPY lib lib
COPY bin bin
USER 65534:65534
EXPOSE 2525 9090
ENTRYPOINT ["bundle", "exec", "ruby", "/app/bin/relay"]

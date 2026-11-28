ARG ELIXIR_VERSION=1.20.5
ARG OTP_VERSION=29.1.2
ARG DEBIAN_VERSION=bookworm-20261123-slim

ARG BUILDER_IMAGE="hexpm/elixir:${ELIXIR_VERSION}-erlang-${OTP_VERSION}-debian-${DEBIAN_VERSION}"
ARG RUNNER_IMAGE="debian:${DEBIAN_VERSION}"

FROM ${BUILDER_IMAGE} AS builder

RUN apt-get update -y && apt-get install -y build-essential git \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

WORKDIR /app

RUN mix local.hex --force && mix local.rebar --force

ENV MIX_ENV="prod"

COPY mix.exs mix.lock ./
COPY mix mix
COPY config/config.exs config/${MIX_ENV}.exs config/
COPY apps apps

RUN mix deps.get --only $MIX_ENV

COPY config/runtime.exs config/
COPY rel rel

# Build-only placeholders: config/runtime.exs is re-evaluated against the
# real environment when the release actually boots, but this Mix/Elixir
# version also evaluates it (for the value only, nothing connects yet)
# while still building the release, so it has to be non-nil here too.
ENV SECRET_KEY_BASE="build_only_placeholder_not_used_at_runtime_0000000000000000"
ENV DATABASE_URL="ecto://build:only@placeholder/not_used_at_runtime"

RUN mix deps.compile
RUN mix assets.deploy
RUN mix release

FROM ${RUNNER_IMAGE}

RUN apt-get update -y && \
    apt-get install -y libstdc++6 openssl libncurses6 locales ca-certificates \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

RUN sed -i '/en_US.UTF-8/s/^# //g' /etc/locale.gen && locale-gen

ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

WORKDIR /app
RUN chown nobody /app

ENV MIX_ENV="prod"

COPY --from=builder --chown=nobody:root /app/_build/${MIX_ENV}/rel/myumbrella ./

USER nobody

CMD ["/app/bin/myumbrella", "start"]

# syntax=docker/dockerfile:1
# Build one app from the monorepo:
#   docker build --target api --build-arg PACKAGE=@calendar/api -t calendar-api .
#   docker build --target web --build-arg PACKAGE=@calendar/web -t calendar-web .

ARG NODE_IMAGE=node:24-bookworm-slim
ARG PNPM_VERSION=12.10.1

# 1. Keep only the target package and its workspace deps
FROM ${NODE_IMAGE} AS pruner
ARG PNPM_VERSION
ARG PACKAGE
RUN npm install -g pnpm@${PNPM_VERSION}
WORKDIR /prune
COPY . .
RUN pnpm dlx turbo@2.11.8 prune ${PACKAGE} --docker

# 2. Install all deps (cached until a package.json or the lockfile changes)
FROM ${NODE_IMAGE} AS deps
ARG PNPM_VERSION
RUN npm install -g pnpm@${PNPM_VERSION}
WORKDIR /app
COPY --from=pruner /prune/out/json/ .
RUN --mount=type=cache,id=pnpm,target=/root/.local/share/pnpm/store \
    pnpm install --frozen-lockfile --ignore-scripts

# 3. Build
FROM deps AS build
ARG PACKAGE
ARG VITE_API_URL=/api
ENV VITE_API_URL=${VITE_API_URL}
COPY --from=pruner /prune/out/full/ .
RUN pnpm turbo run build --filter=${PACKAGE}

# 4. Production-only node_modules for the API
FROM ${NODE_IMAGE} AS prod-deps
ARG PNPM_VERSION
RUN npm install -g pnpm@${PNPM_VERSION}
WORKDIR /app
COPY --from=pruner /prune/out/json/ .
RUN --mount=type=cache,id=pnpm,target=/root/.local/share/pnpm/store \
    pnpm install --frozen-lockfile --prod --ignore-scripts

# API: distroless, non-root, no shell
FROM gcr.io/distroless/nodejs24-debian13:nonroot AS api
WORKDIR /app
ENV NODE_ENV=production PORT=8080
COPY --from=prod-deps --chown=nonroot:nonroot /app/ .
COPY --from=pruner --chown=nonroot:nonroot /prune/out/full/apps/api/ ./apps/api/
WORKDIR /app/apps/api
EXPOSE 8080
USER nonroot
CMD ["index.js"]

# Web: static files on unprivileged nginx (port 8080, non-root)
FROM nginxinc/nginx-unprivileged:1.29-alpine AS web
USER root
RUN apk upgrade --no-cache
USER 101
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/apps/web/dist/ /usr/share/nginx/html/
EXPOSE 8080

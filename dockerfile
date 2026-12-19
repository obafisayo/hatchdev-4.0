# =========================================================
# Hatchdev API - Dockerfile (Week 24)
# A Dockerfile is the RECIPE. `docker build` turns it into
# an IMAGE (the packaged meal). `docker run` starts a
# CONTAINER (the meal being served).
# =========================================================

# ---------- STAGE 1: build ----------
# Start from an official image that already has Node 22.
# "alpine" = a tiny Linux, so the image stays small.
FROM node:22-alpine AS build

# Every command below runs inside /app in the container.
WORKDIR /app

# Copy ONLY the package files first, then install.
# Docker caches each step (layer). If package.json didn't
# change, the next build reuses this slow step for free.
COPY package*.json ./
RUN npm ci

# Now copy the rest of the source code...
COPY . .
# ...and compile TypeScript -> JavaScript in dist/
RUN npm run build

# ---------- STAGE 2: run ----------
# Start again from a clean Node image. Nothing from stage 1
# comes along unless we copy it on purpose.
FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production

# Production dependencies only (no TypeScript, no @types)
COPY package*.json ./
RUN npm ci --omit=dev

# Take just the compiled output from the build stage
COPY --from=build /app/dist ./dist

# Documents the port the app listens on (PORT env var wins)
EXPOSE 5000

# The command that runs when a container starts
CMD ["node", "dist/index.js"]

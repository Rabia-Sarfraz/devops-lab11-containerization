# =========================
# Stage 1: Build Stage
# =========================
FROM node:20 AS build

WORKDIR /app

# Copy dependency files first
COPY package*.json ./

# Install dependencies
RUN npm install

# Copy all project files
COPY . .

# Create a simple build output folder
RUN mkdir dist && cp src/server.js dist/server.js


# =========================
# Stage 2: Production Stage
# =========================
FROM node:20-alpine

WORKDIR /app

# Create non-root user
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Copy only required files
COPY --from=build /app/dist ./dist
COPY package*.json ./

# Install ONLY production dependencies
RUN npm install --omit=dev && npm cache clean --force

USER appuser

CMD ["node", "dist/server.js"]

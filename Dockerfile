# ===========================
# 1️⃣ BUILD STAGE
# ===========================
FROM node:20-alpine AS builder

# Set working directory
WORKDIR /app

# Copy only package files first (for better caching)
COPY package*.json ./

# Install all deps (including devDeps for TypeScript)
RUN npm ci

# Copy full source
COPY . .

# Build TypeScript to JavaScript
RUN npm run build

# ===========================
# 2️⃣ RUNTIME STAGE
# ===========================
FROM node:20-alpine AS runner

# Create non-root user for security
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /app

# Copy only production dependencies
COPY package*.json ./
RUN npm ci --only=production

# Copy built JS from builder
COPY --from=builder /app/dist ./dist

# Change ownership (so non-root user can access)
RUN chown -R appuser:appgroup /app

USER appuser

# Set NODE_ENV to production
ENV NODE_ENV=production
ENV PORT=3000

EXPOSE 3000

# Start the compiled app
CMD ["node", "dist/index.js"]

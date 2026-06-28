# Use an official Node.js runtime as the base image
FROM node:18-slim

# Install Python and pip
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    build-essential \
    python3-dev \
    && rm -rf /var/lib/apt/lists/*

# Set working directory in container
WORKDIR /app

# Copy package configurations first to leverage Docker layer caching
COPY package*.json ./
COPY requirements.txt ./

# Install Node dependencies
RUN npm install

# Install Python dependencies (allowing global install for container context)
RUN pip3 install --no-cache-dir -r requirements.txt --break-system-packages || \
    pip3 install --no-cache-dir -r requirements.txt

# Copy the rest of the application files
COPY . .

# Build the application (runs Vite build & esbuild server compilation)
RUN npm run build

# Expose the Express port (3000 by default)
EXPOSE 3000

# Set production environment variables
ENV NODE_ENV=production
ENV PORT=3000

# Start the Express server which automatically spawns the Python microservice
CMD ["npm", "start"]

# Stage 1: Build the Flutter Web application
FROM ghcr.io/cirruslabs/flutter:stable AS build

# Set the working directory
WORKDIR /app

# Copy dependency files first for better Docker layer caching
COPY pubspec.yaml pubspec.lock ./

# Install Flutter dependencies
RUN flutter pub get

# Copy the application source code
COPY . .

# Build the Flutter Web application
RUN flutter build web --release


# Stage 2: Serve the compiled application
FROM nginx:alpine

# Remove the default Nginx website
RUN rm -rf /usr/share/nginx/html/*

# Copy the Flutter Web build into Nginx
COPY --from=build /app/build/web /usr/share/nginx/html

# Expose the HTTP port
EXPOSE 80

# Start Nginx in the foreground
CMD ["nginx", "-g", "daemon off;"]
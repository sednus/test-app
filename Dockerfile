# Use an official Flutter SDK image as the base
FROM ghcr.io/cirruslabs/flutter:3.22.0

# Set the working directory
WORKDIR /app

# Copy project files into the container
COPY . .

# Ensure dependencies are installed
RUN flutter pub get

# Build the web version of the application
RUN flutter build web

# Use a lightweight web server to serve the app
FROM nginx:alpine
COPY --from=0 /app/build/web /usr/share/nginx/html

# Expose port 80
EXPOSE 80

# Start Nginx
CMD ["nginx", "-g", "daemon off;"]
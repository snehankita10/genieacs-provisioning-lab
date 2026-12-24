# Start with an official Node.js base image
FROM node:22-bookworm-slim

# Set the working directory inside the container
WORKDIR /opt/genieacs

# Install the stable GenieACS release
RUN npm install -g genieacs@1.2.16

# Expose GenieACS service ports
EXPOSE 7547 7557 7567 3000

# Default service when the container starts
CMD ["genieacs-cwmp"]

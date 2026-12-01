FROM node:20-alpine
WORKDIR /app
COPPY package*.json ./
RUN npm install
COPY . .
EXPOSE 3000
USER 1000
CMD ["node", "server.js"]

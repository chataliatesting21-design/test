docker build -t todolist-api .

docker run -d \
  --name todolist-api \
  --network todolist-network \
  -p 8080:8080 \
  -e DB_HOST=postgres-container \
  -e DB_PORT=5432 \
  -e DB_USER=todouser \
  -e DB_PASSWORD=todopass \
  -e DB_NAME=todolist \
  -e DB_SSLMODE=disable \
  -e JWT_SECRET=your-super-secret-jwt-key-minimum-32-characters-long \
  -e GIN_MODE=release \
  -e ENVIRONMENT=development \
  todolist-api:latest
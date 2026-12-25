docker build -t duett . --no-cache
docker run -d \
  --name duett \
  -p 3003:3003 \
  -v duett_data:/app/data \
  -e BASE_PATH=/duett \
  -e PRIVACY_NAME -e PRIVACY_ADDRESS -e PRIVACY_EMAIL -e PRIVACY_LOG_RETENTION \
  --restart unless-stopped \
  duett
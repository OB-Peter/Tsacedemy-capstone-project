# TaskApp Frontend

React + TypeScript + Vite frontend for TaskApp.

## Setup

```bash
npm install
npm run dev
Environment Variables
Variable	Default	Description
VITE_API_URL	http://localhost:5000/api	Backend API URL
Build
Bash

npm run build
Docker
Bash

docker build \
  --build-arg VITE_API_URL=https://api.tife.name.ng/api \
  -t obpeter/taskapp-frontend:latest .

docker push obpeter/taskapp-frontend:latest
Deploy
Bash

kubectl set image deployment/frontend \
  frontend=obpeter/taskapp-frontend:latest \
  -n taskapp

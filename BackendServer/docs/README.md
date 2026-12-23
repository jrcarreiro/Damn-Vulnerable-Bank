# Backend API server for Damn Vulnerable Bank

This application starts an API server that serves incoming requests from the Android and Mac clients.

## Installation

### With docker
- `cd BackendServer`
- `docker-compose up --build`
- `curl <IP>:<port>/api/health/check`

Docker publishes the API on port 3000.

### Without docker
- Install Node.js, npm, and MySQL 8
- Point `config/config.json` at your MySQL host. The committed file uses host `mysql` for Docker. For a local server, use `127.0.0.1`.
- Populate the database with `database/schema+data.sql`
- `npm install`
- `npm start`
- Request `/api/health/check`

The Mac app can usually reach a local backend at `http://127.0.0.1:3000`.

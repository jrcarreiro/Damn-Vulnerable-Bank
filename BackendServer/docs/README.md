# Backend API server for Damn Vulnerable Bank

This application starts an API server that serves incoming requests from the Android, Swift iOS, hybrid, Mac, and Flutter iOS clients.

## Installation

### With docker
- `cd BackendServer`
- `docker-compose up --build`
- `curl <IP>:<port>/api/health/check`

Docker publishes the API on port 3000.

### Without docker
- Install dependencies
    - Node.js
    - npm
    - MySQL 8
- Point `config/config.json` at your MySQL host. The committed file uses host `mysql` for Docker. For a local server, use `127.0.0.1`.
- Populate the database
    - `cat database/schema+data.sql | mysql -u root -p`
- Install npm packages
    - `npm install`
- Start the application server
    - `npm start`
- Make a request to `/api/health/check`

The iOS simulator and the Mac app can usually reach a local backend at `http://127.0.0.1:3000`.

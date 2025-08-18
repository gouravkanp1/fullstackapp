# Backend API for Flutter Fullstack App

This is a RESTful API built with Node.js, Express.js, and MongoDB that serves as the backend for the Flutter fullstack application.

## Features

- User authentication (register/login) with JWT
- Profile management with image upload
- Secure password hashing
- Input validation
- Rate limiting and security headers
- MVC architecture

## Prerequisites

- Node.js (v14 or higher)
- MongoDB (local or Atlas URI)
- npm or yarn package manager

## Setup Instructions

1. Install dependencies:
   ```bash
   npm install
   ```

2. Create a `.env` file in the root directory with the following variables:
   ```env
   PORT=5000
   MONGODB_URI=mongodb://localhost:27017/fullstack_app
   JWT_SECRET=your_jwt_secret_key_here
   JWT_EXPIRE=30d
   UPLOAD_PATH=uploads
   ```

3. Create an 'uploads' directory in the root folder:
   ```bash
   mkdir uploads
   ```

4. Start the development server:
   ```bash
   npm run dev
   ```

## API Endpoints

### Authentication

#### Register User
- **POST** `/api/auth/register`
- Body:
  ```json
  {
    "name": "John Doe",
    "email": "john@example.com",
    "password": "password123"
  }
  ```

#### Login User
- **POST** `/api/auth/login`
- Body:
  ```json
  {
    "email": "john@example.com",
    "password": "password123"
  }
  ```

### User Profile

#### Get Profile
- **GET** `/api/user/profile`
- Headers: `Authorization: Bearer <token>`

#### Update Profile
- **PUT** `/api/user/update-profile`
- Headers: `Authorization: Bearer <token>`
- Body (multipart/form-data):
  - name (optional)
  - profilePhoto (optional, file)

## Security Features

- Password hashing using bcrypt
- JWT authentication
- Rate limiting
- CORS enabled
- Helmet security headers
- Input validation
- File upload validation

## Error Handling

The API returns appropriate HTTP status codes and error messages in JSON format:

```json
{
  "message": "Error message here"
}
```

or validation errors:

```json
{
  "errors": [
    {
      "msg": "Error message here",
      "param": "field_name"
    }
  ]
}
```
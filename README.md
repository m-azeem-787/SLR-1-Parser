# SLR-1 Parser

A simple **SLR(1) parser** project built with a **Flask backend** and a **Flutter frontend**. The application allows users to enter expressions and view the parsing process using an SLR(1) parsing algorithm.

## Features

* SLR(1) parsing implementation
* User-friendly Flutter interface
* Flask REST API backend
* Displays parsing results and steps
* Educational project for learning compiler design concepts

## Grammar Used

The parser currently supports the following grammar:

```text
E → T + E
E → T
T → i
```

## Project Structure

```text
SLR-1-Parser/
│
├── backend/
│   └── app.py
│
└── parser_ui/
    ├── lib/
    ├── android/
    ├── ios/
    ├── web/
    └── pubspec.yaml
```

## Requirements

### Backend

* Python 3.x
* Flask
* Flask-CORS

### Frontend

* Flutter SDK

## Backend Setup

1. Navigate to the backend directory:

```bash
cd backend
```

2. Install dependencies:

```bash
pip install flask flask-cors
```

3. Run the server:

```bash
python app.py
```

The backend will start on:

```text
http://127.0.0.1:5000
```

## Frontend Setup

1. Navigate to the Flutter project:

```bash
cd parser_ui
```

2. Install dependencies:

```bash
flutter pub get
```

3. Run the application:

```bash
flutter run
```

## API Endpoint

### POST /parse

Request:

```json
{
  "input": "id+id"
}
```

Response:

```json
{
  "accepted": true,
  "steps": [...]
}
```

## Example

Input:

```text
id+id
```

Output:

```text
Accepted
```

along with the parser's shift/reduce steps.



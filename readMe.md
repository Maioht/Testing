# Parallel POST Automation Demo

This project demonstrates how to combine **Robot Framework**, **Browser automation**, and a custom **Python concurrency library** to perform load-style parallel POST requests against an API endpoint.  

It is intended as an example of:
- Web automation (login, cookie extraction)
- Session handling
- Concurrent HTTP requests using Python
- Integration of Python libraries inside Robot Framework
- Test automation patterns & reusability

This repo contains **anonymized and pseudonymized code** suitable for demonstration and learning purposes.

---

## Features

### Robot Framework
- Browser-based login using `Browser` library
- Session cookie extraction
- Sending multiple POST requests in parallel
- Configurable request count, workers, and payload
- Clean keyword separation and reusable suite setup

### Python Library (`pseudo`)
- Threaded parallel POST execution via `ThreadPoolExecutor`
- Response collection with metadata:
  - Index
  - Status code
  - Snippet of response text
  - Elapsed time
- Optional throttling between requests
- Graceful exception handling
- Designed to integrate naturally with Robot Framework

---

## Project Structure
├── robot-tests/
│ └── pseudo.robot # Robot Framework test suite
├── python-lib/
│ └── pseudo.py # Concurrent POST implementation
└── README.md

##  Usage

### 1. Install dependencies

```bash
pip install robotframework robotframework-browser requests
rfbrowser init

### 2. Run the Robot test

robot pseudo.robot


### 3. Example Output

Index=0  Status=200  Time=0.142
Index=1  Status=200  Time=0.139
Index=2  Status=200  Time=0.144


Example Robot Test Summary

Opens a browser

Logs in to a demo site (https://example.com/login)

Reads session cookie (SESSIONID)

Sends configurable number of POST requests using the Python library

Logs success/fail status for each parallel request



## Why This Repo Exists

This repository demonstrates:

Real-world automation patterns

API stress testing

Practical integration between Robot Framework and Python

Reusable testing utilities


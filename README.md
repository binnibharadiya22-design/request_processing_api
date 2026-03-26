# Request Processing API

## Overview

This is a Ruby on Rails API-only application that processes incoming requests asynchronously using background jobs. It is designed to handle real-world scenarios like duplicate requests, retries, failures, and concurrency.

## Tech Stack
Rails - 8.1.2.1 (API mode),
Ruby - 3.4.4

## Features

* REST API to create and track requests
* Background job processing using Sidekiq
* Idempotency support to prevent duplicate processing
* Retry mechanism for failed jobs
* Concurrency-safe design using DB constraints and locking
* Request lifecycle tracking (`pending`, `processing`, `completed`, `failed`, `cancelled`)
* Cancellation support
* Logging for debugging and observability

## Architecture

Client → API → Database → Background Job (Sidekiq)

1. Client sends request with `Idempotency-Key`
2. API stores request with `pending` status
3. Background job processes the request
4. Status updated based on result

## Idempotency Mechanism

* Each request requires an `Idempotency-Key` header
* Unique DB index prevents duplicate records
* Duplicate requests return the existing record instead of reprocessing

## Retry & Failure Handling

* Background jobs automatically retry on failure
* Failures are stored with `error_message`
* Job is idempotent to ensure safe retries without duplication

## Concurrency Handling

* Unique DB constraint on `idempotency_key`
* Handles race conditions using exception handling
* Uses row-level locking (`with_lock`) in job processing

## Cancellation Handling

* Requests can be cancelled via API
* Background job checks cancellation before and during execution

## API Endpoints

### Create Request

POST /api/v1/request_records

Headers:
Idempotency-Key: unique_key

Body:
{
"data": "sample input"
}

---

### Get Request Status

GET /api/v1/request_records/:id

### Cancel Request

POST /api/v1/request_records/:id/cancel

## Database Design

* `idempotency_key` (unique)
* `status`
* `payload` (jsonb)
* `response` (jsonb)
* `error_message`

## Tech Stack

* Ruby on Rails (API mode)
* PostgreSQL
* Sidekiq + Redis

## Setup Instructions

git clone <repo-url>
cd request_processing_api
bundle install
rails db:create db:migrate

# Start Redis

redis-server

# Start Rails server

rails s

# Start Sidekiq

bundle exec sidekiq

## AI Usage

AI tools (ChatGPT) were used to assist with:

* Project structure
* Designing idempotency and retry mechanisms
* Improving error handling and concurrency handling

<a id="readme-top"></a>

<div align="center">
  <img src=".github/img/api_rails.png" alt="Rails Header">

  <h3>OT367-SERVER-API</h3>
  <p>RESTful JSON API for a non-profit organization, built with Ruby on Rails.</p>

  ![CI](https://github.com/Tinix/OT367-SERVER-API/actions/workflows/ci.yml/badge.svg)
</div>

<details>
  <summary>Table of Contents</summary>
  <ol>
    <li><a href="#about-the-project">About The Project</a></li>
    <li><a href="#built-with">Built With</a></li>
    <li><a href="#getting-started">Getting Started</a></li>
    <li><a href="#authentication">Authentication</a></li>
    <li><a href="#endpoints">Endpoints</a></li>
    <li><a href="#schema">Schema</a></li>
    <li><a href="#testing">Testing</a></li>
    <li><a href="#roadmap">Roadmap</a></li>
    <li><a href="#license">License</a></li>
  </ol>
</details>

## About The Project

OT367-SERVER-API is the backend of a website for a non-profit organization (NGO). It exposes a
versioned REST API (`/api/v1`) that serves the organization's public information, news
(announcements), categories and roles, and handles user registration and login with JSON Web
Tokens.

Main features:

- User registration and login with **JWT** authentication and `bcrypt` passwords.
- **Role based authorization** (`admin` / `user`).
- **Soft delete** of records with [`discard`](https://github.com/jhawthorn/discard).
- Image uploads with **Active Storage** (local disk in development, Amazon S3 ready for production).
- Responses serialized following the **JSON:API** spec with `jsonapi-serializer`.
- Pagination with `kaminari`.
- Welcome email sent on sign up with Action Mailer.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Built With

![Ruby](https://img.shields.io/badge/Ruby-CC342D?style=for-the-badge&logo=ruby&logoColor=white)
![Ruby on Rails](https://img.shields.io/badge/Ruby_on_Rails-CC0000?style=for-the-badge&logo=ruby-on-rails&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)
<img src=".github/img/rspec_badge.png" alt="RSpec Badge" height="27">

| Tool       | Version |
| ---------- | ------- |
| Ruby       | 3.2.2   |
| Rails      | 7.1     |
| PostgreSQL | 12+     |
| RSpec      | 6.0     |

Other gems: `jwt`, `bcrypt`, `discard`, `jsonapi-serializer`, `kaminari`, `aws-sdk-s3`,
`image_processing`, `factory_bot_rails`, `faker`, `shoulda-matchers`, `simplecov`, `rubocop`.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Getting Started

### Prerequisites

- Ruby 3.2.2 (a `.tool-versions` file is included for [asdf](https://asdf-vm.com/))
- PostgreSQL running locally
- [libvips](https://www.libvips.org/) for image processing

### Installation

```bash
git clone https://github.com/Tinix/OT367-SERVER-API.git
cd OT367-SERVER-API
bundle install
bin/rails db:setup   # creates the database, loads the schema and the seed data
bin/rails server
```

The API is now available at `http://localhost:3000`. You can check it is alive with
`GET http://localhost:3000/up`.

### Running with Docker

The `Dockerfile` builds the production image and `compose.yaml` runs it together with PostgreSQL:

```bash
docker compose up --build
```

The API is served on `http://localhost:3000`. On the first start the entrypoint runs
`db:prepare`, which creates the database, loads the schema and the seed data. Uploaded files
and the database are kept in Docker volumes. For a real deployment set `SECRET_KEY_BASE`,
`JWT_SECRET` and `OT367_SERVER_DATABASE_PASSWORD` in your environment or in a `.env` file.

### Seed data

`bin/rails db:seed` creates the `admin` and `user` roles, an organization, a category and an
admin user:

| Email               | Password                                   |
| ------------------- | ------------------------------------------ |
| `admin@example.com` | `password123` (or the `ADMIN_PASSWORD` env) |

### Environment variables

| Variable                          | Description                                                       |
| --------------------------------- | ----------------------------------------------------------------- |
| `JWT_SECRET`                      | Secret used to sign tokens. Defaults to Rails' `secret_key_base`. |
| `ADMIN_PASSWORD`                  | Password for the seeded admin user.                               |
| `OT367_SERVER_DATABASE_PASSWORD`  | Database password in production.                                  |
| `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_BUCKET` | Amazon S3 storage in production.      |
| `SECRET_KEY_BASE`                 | Rails secret in production.                                       |
| `ACTIVE_STORAGE_SERVICE`          | Storage in production: `amazon` (default) or `local`.             |
| `RAILS_FORCE_SSL`                 | Force HTTPS in production. Defaults to `true`.                    |
| `SENDGRID_API_KEY`                | SendGrid key used to send the welcome email in production.        |
| `MAIL_DELIVERY_METHOD`            | Mail delivery in production: `smtp` (default) or `test`.          |

A `.env` file is supported through `dotenv-rails`.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Authentication

Register or log in to get a token, then send it in the `Authorization` header:

```
Authorization: Bearer <token>
```

Tokens expire after 24 hours. Endpoints marked **admin** require a user with the `admin` role.

```bash
# Register
curl -X POST http://localhost:3000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{"user": {"first_name": "Jane", "last_name": "Doe", "email": "jane@example.com", "password": "secret123"}}'

# Log in
curl -X POST http://localhost:3000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"user": {"email": "jane@example.com", "password": "secret123"}}'
```

Both return:

```json
{
  "user": {
    "data": {
      "id": "1",
      "type": "user",
      "attributes": { "email": "jane@example.com", "first_name": "Jane", "last_name": "Doe", "role_id": 2 }
    }
  },
  "token": "eyJhbGciOiJIUzI1NiJ9..."
}
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Endpoints

All endpoints are under `/api/v1` and return JSON.

| Method      | Path                    | Access | Description                                  |
| ----------- | ----------------------- | ------ | -------------------------------------------- |
| `POST`      | `/auth/register`        | public | Create a user (role `user`) and get a token   |
| `POST`      | `/auth/login`           | public | Log in and get a token                        |
| `GET`       | `/organizations/public` | public | Public data of the organization               |
| `POST`      | `/organizations/public` | admin  | Create the organization                       |
| `GET`       | `/announcements`        | public | List announcements (paginated, `?page=2`)     |
| `POST`      | `/categories`           | admin  | Create a category                             |
| `GET`       | `/roles`                | admin  | List roles                                    |
| `GET`       | `/roles/:id`            | admin  | Show a role                                   |
| `POST`      | `/roles`                | admin  | Create a role                                 |
| `PATCH/PUT` | `/roles/:id`            | admin  | Update a role                                 |
| `DELETE`    | `/roles/:id`            | admin  | Soft delete a role                            |

### Status codes

| Code  | When                                             |
| ----- | ------------------------------------------------ |
| `200` | Success                                          |
| `201` | Resource created                                 |
| `204` | Resource deleted                                 |
| `400` | Required parameters are missing                  |
| `401` | Missing/invalid token or wrong credentials       |
| `403` | The user does not have the required role         |
| `404` | Resource not found                               |
| `422` | Validation errors (returned under `errors`)      |

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Schema

```
roles           id, name, description, discarded_at
users           id, first_name, last_name, email (unique), password_digest, role_id, discarded_at
organizations   id, name, email (unique), welcome_text, address, phone, about_us_text, discarded_at
slides          id, text, order, organization_id, discarded_at   (unique: organization_id + order)
categories      id, name, description, discarded_at
announcements   id, name, content, category_id, discarded_at
members         id, name, description, linkedin_url, facebook_url, instagram_url, discarded_at
testimonials    id, name, content
```

Users, organizations, slides, categories, announcements, members and testimonials can have an
attached image (Active Storage).

```
Role 1 ── * User
Organization 1 ── * Slide
Category 1 ── * Announcement
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Testing

```bash
bin/rails db:test:prepare
bundle exec rspec       # model and request specs, coverage report in coverage/
bundle exec rubocop     # code style
```

GitHub Actions runs the specs and RuboCop on every push and pull request
(`.github/workflows/ci.yml`). An Amazon ECS deploy workflow is included
(`.github/workflows/aws.yml`). It only runs manually, after you fill in your AWS settings.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Roadmap

The database and models for these resources exist but they have no endpoints yet:

- [ ] Members CRUD
- [ ] Slides CRUD
- [ ] Testimonials CRUD
- [ ] Announcements create/update/delete
- [ ] Categories index/show/update/delete
- [ ] Users profile update and delete

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the MIT License. See [`LICENSE`](LICENSE) for more information.

Author: Daniel Tinivella — [@Tinix](https://github.com/Tinix)

<p align="right">(<a href="#readme-top">back to top</a>)</p>
